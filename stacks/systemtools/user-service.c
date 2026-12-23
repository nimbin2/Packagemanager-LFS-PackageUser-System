/* AI-modified: Claude Opus 5.5 (1.14.629) */
/*
 * user-service.c -- user-service: the root actions the desktop user may run,
 * and nothing else.
 *
 *   user-service                      what may be run, and what each does
 *   user-service <action> <args...>   run it as root
 *
 * The tools ask for it themselves: `microphone enable`, run as you, runs
 * `user-service microphone enable`.  What may run is one root-owned list:
 *
 *   /etc/pkgusr/user-service.conf    written by the systemtools step
 *   /etc/pkgusr/user-service.local   your own lines (optional)
 *
 *   <action>  <script>  <first arguments allowed, |-separated>  <what it does>
 *   owner <account>       a script may be this account's (else root's only)
 *
 * Installed setuid root, mode 4750 root:<desktop user>: nobody else can even
 * run it.  Before anything runs as root:
 *   - the caller is the desktop user (/etc/pkgusr/desktop-user) or root;
 *   - the lists, and every directory above them, are root's alone (owned by
 *     root, not writable by group or others), or nothing is read;
 *   - the action is on the list, and the first argument is one it allows;
 *   - every argument is short, of letters, digits, space, ._%:+=@,- and
 *     UTF-8 -- no /, no quote, no $, no shell character: a script that puts
 *     one into a path or a file other shells read cannot be led astray
 *     (wifi names a file after the network; cursor writes a sourced file);
 *     never "." or "..", and few of them;
 *   - the script is a regular file nobody but its owner can change, owned by
 *     root or an `owner` account of the list (the package user the
 *     systemtools step installs as) -- never the caller -- in directories
 *     only root can change (sticky ones too);
 *   - the environment is a new one: a fixed PATH, root's HOME, the caller's
 *     name in USER_SERVICE_CALLER, a few locale/terminal values that pass a
 *     strict check -- nothing else of the caller's;
 *   - root's ids, no supplementary groups, umask 022, the working
 *     directory /, no open files but 0-2; the call goes to syslog
 *     (authpriv: who, the action, its first argument -- never a password);
 *   - execv, no shell.
 */
#define _GNU_SOURCE
#include <errno.h>
#include <fcntl.h>
#include <grp.h>
#include <limits.h>
#include <pwd.h>
#include <stdarg.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/types.h>
#include <syslog.h>
#include <unistd.h>

/* compiled in, never taken from the environment (the suite builds a copy
 * with its own paths; the installed one has these) */
#ifndef US_CONF
#define US_CONF "/etc/pkgusr/user-service.conf"
#endif
#ifndef US_LOCAL
#define US_LOCAL "/etc/pkgusr/user-service.local"
#endif
#ifndef US_DESKTOP_USER
#define US_DESKTOP_USER "/etc/pkgusr/desktop-user"
#endif

#define MAX_ACTIONS 64
#define MAX_OWNERS 8
#define MAX_ARGS 32
#define MAX_ARG 512
#define MAX_LINE 1024

struct action {
    char name[33];
    char path[PATH_MAX];
    char allow[512];
    char desc[256];
};

static void die(const char *fmt, ...)
{
    va_list ap;
    fputs("user-service: ", stderr);
    va_start(ap, fmt);
    vfprintf(stderr, fmt, ap);
    va_end(ap);
    fputc('\n', stderr);
    exit(1);
}

/* root's alone: owned by root, not writable by group or others -- a sticky
 * directory excepted, where only a file's owner can replace it */
static int roots_alone(const struct stat *st)
{
    if (st->st_uid != 0)
        return 0;
    if (st->st_mode & (S_IWGRP | S_IWOTH))
        return S_ISDIR(st->st_mode) && (st->st_mode & S_ISVTX);
    return 1;
}

/* every directory above <path>, up to / */
static int dirs_above_ok(const char *path, char *why, size_t n)
{
    char d[PATH_MAX];
    struct stat st;
    char *s;

    if (strlen(path) >= sizeof d)
        return snprintf(why, n, "%s: path too long", path), 0;
    strcpy(d, path);
    while ((s = strrchr(d, '/')) != NULL) {
        if (s == d)
            s[1] = '\0';
        else
            *s = '\0';
        if (stat(d, &st) != 0 || !S_ISDIR(st.st_mode))
            return snprintf(why, n, "%s: not a directory", d), 0;
        if (!roots_alone(&st))
            return snprintf(why, n, "%s can be changed by others than root", d), 0;
        if (strcmp(d, "/") == 0)
            break;
    }
    return 1;
}

/* a list file: missing (fine when optional), or root's alone, not a link */
static int list_ok(const char *file, int optional)
{
    struct stat st;
    char why[PATH_MAX + 64];

    if (lstat(file, &st) != 0) {
        if (optional && errno == ENOENT)
            return 0;
        die("%s: %s", file, strerror(errno));
    }
    if (!S_ISREG(st.st_mode))
        die("%s is not a regular file -- not read", file);
    if (!roots_alone(&st))
        die("%s can be changed by others than root -- not read", file);
    if (!dirs_above_ok(file, why, sizeof why))
        die("%s -- not read", why);
    return 1;
}

static int name_ok(const char *s, size_t max)
{
    size_t i, n = strlen(s);
    if (n == 0 || n > max)
        return 0;
    for (i = 0; i < n; i++)
        if (!((s[i] >= 'a' && s[i] <= 'z') || (s[i] >= '0' && s[i] <= '9') ||
              s[i] == '-' || s[i] == '_'))
            return 0;
    return 1;
}

static uid_t owners[MAX_OWNERS];
static int n_owners;

/* "<action> <script> <allowed> <what it does...>" or "owner <account>" per line */
static void load(const char *file, int optional, struct action *a, int *n)
{
    FILE *f;
    char line[MAX_LINE];
    int lno = 0;

    if (!list_ok(file, optional))
        return;
    if ((f = fopen(file, "r")) == NULL)
        die("%s: %s", file, strerror(errno));
    while (fgets(line, sizeof line, f) != NULL) {
        char *name, *path, *allow, *desc, *save = NULL;
        struct action *x = NULL;
        int i;

        lno++;
        line[strcspn(line, "\r\n")] = '\0';
        name = strtok_r(line, " \t", &save);
        if (name == NULL || name[0] == '#')
            continue;
        path = strtok_r(NULL, " \t", &save);
        if (strcmp(name, "owner") == 0) {
            struct passwd *o = path ? getpwnam(path) : NULL;
            if (o == NULL)
                die("%s:%d: owner %s: no such account", file, lno, path ? path : "?");
            if (o->pw_uid == getuid() && getuid() != 0)
                die("%s:%d: owner %s is you -- a script you can change is not run as root", file, lno, path);
            if (n_owners >= MAX_OWNERS)
                die("%s: more than %d owners", file, MAX_OWNERS);
            owners[n_owners++] = o->pw_uid;
            continue;
        }
        allow = strtok_r(NULL, " \t", &save);
        desc = save ? save + strspn(save, " \t") : "";
        if (!name_ok(name, 32) || path == NULL || path[0] != '/' || allow == NULL ||
            strlen(path) >= sizeof x->path || strlen(allow) >= sizeof x->allow)
            die("%s:%d: not <action> <script> <allowed> <what it does>", file, lno);
        /* a later line (the .local) replaces an action of the same name */
        for (i = 0; i < *n; i++)
            if (strcmp(a[i].name, name) == 0)
                x = &a[i];
        if (x == NULL) {
            if (*n >= MAX_ACTIONS)
                die("%s: more than %d actions", file, MAX_ACTIONS);
            x = &a[(*n)++];
        }
        snprintf(x->name, sizeof x->name, "%s", name);
        snprintf(x->path, sizeof x->path, "%s", path);
        snprintf(x->allow, sizeof x->allow, "%s", allow);
        snprintf(x->desc, sizeof x->desc, "%s", desc);
    }
    fclose(f);
}

static int allowed(const char *allow, const char *first)
{
    char buf[512], *t, *save = NULL;

    snprintf(buf, sizeof buf, "%s", allow);
    for (t = strtok_r(buf, "|", &save); t != NULL; t = strtok_r(NULL, "|", &save))
        if (strcmp(t, "*") == 0 || strcmp(t, first) == 0)
            return 1;
    return 0;
}

/* letters, digits, space, ._%:+=@,- and UTF-8 bytes (a Wi-Fi name may have
 * them) -- nothing a path or a shell gives a meaning: no /, quotes, $, `,
 * \, ;, |, &, <, >, (, ), {, }, [, ], *, ?, ~, !, #; not "." or ".."; short */
static int arg_ok(const char *s)
{
    size_t n = strlen(s), i;
    if (n > MAX_ARG || strcmp(s, ".") == 0 || strcmp(s, "..") == 0)
        return 0;
    for (i = 0; i < n; i++) {
        unsigned char c = (unsigned char)s[i];
        if (c >= 0x80 || (c >= 'a' && c <= 'z') || (c >= 'A' && c <= 'Z') ||
            (c >= '0' && c <= '9') || (c != 0 && strchr(" ._%:+=@,-", c) != NULL))
            continue;
        return 0;
    }
    return 1;
}

/* the script: a regular executable file, changeable by its owner alone,
 * not the caller's, in directories only root can change */
static void script_ok(const char *path, uid_t caller, char *real)
{
    struct stat st;
    char why[PATH_MAX + 64];

    if (realpath(path, real) == NULL)
        die("%s: %s", path, strerror(errno));
    if (stat(real, &st) != 0 || !S_ISREG(st.st_mode))
        die("%s is not a regular file", real);
    if (!(st.st_mode & S_IXUSR))
        die("%s is not executable", real);
    if (st.st_mode & (S_IWGRP | S_IWOTH))
        die("%s can be changed by others than its owner -- not run", real);
    if (st.st_uid == caller && caller != 0)
        die("%s is yours -- a script you can change is not run as root", real);
    if (st.st_uid != 0) {
        int i, ok = 0;
        for (i = 0; i < n_owners; i++)
            if (owners[i] == st.st_uid)
                ok = 1;
        if (!ok)
            die("%s belongs to uid %u, not root nor an `owner` of the list -- not run",
                real, (unsigned)st.st_uid);
    }
    if (!dirs_above_ok(real, why, sizeof why))
        die("%s -- %s not run", why, real);
}

/* a value kept from the caller's environment: short, and of a strict set */
static const char *kept(const char *name)
{
    const char *v = getenv(name);
    size_t i;
    if (v == NULL || strlen(v) == 0 || strlen(v) > 64)
        return NULL;
    for (i = 0; v[i]; i++)
        if (!((v[i] >= 'a' && v[i] <= 'z') || (v[i] >= 'A' && v[i] <= 'Z') ||
              (v[i] >= '0' && v[i] <= '9') || strchr("._-@:+=", v[i])))
            return NULL;
    return v;
}

static void list(const struct action *a, int n)
{
    int i, w = 6;
    for (i = 0; i < n; i++)
        if ((int)strlen(a[i].name) > w)
            w = (int)strlen(a[i].name);
    printf("user-service -- what you may run as root (%s):\n", US_CONF);
    for (i = 0; i < n; i++)
        printf("  %-*s  %-28s  %s\n", w, a[i].name, a[i].allow, a[i].desc);
    if (n == 0)
        printf("  (nothing)\n");
    printf("The tools ask for it themselves: `microphone enable` is enough.\n");
}

int main(int argc, char **argv)
{
    struct action a[MAX_ACTIONS];
    struct action *x = NULL;
    struct passwd *pw;
    char caller[64], real[PATH_MAX], logargs[128];
    const char *keep_names[] = { "TERM", "LANG", "LC_ALL", "COLORTERM", "NO_COLOR" };
    const char *keep_vals[5];
    char *nargv[MAX_ARGS + 2];
    uid_t ruid = getuid();
    int n = 0, i, fd;
    long maxfd;

    /* 0-2 open, so no file the script opens lands on them */
    for (fd = 0; fd <= 2; fd++)
        if (fcntl(fd, F_GETFD) == -1 && open("/dev/null", O_RDWR) != fd)
            return 1;

    if ((pw = getpwuid(ruid)) == NULL)
        die("who are you? (uid %u has no passwd entry)", (unsigned)ruid);
    if (strlen(pw->pw_name) >= sizeof caller || strpbrk(pw->pw_name, " \t\n=") != NULL)
        die("an account name this cannot pass on: %s", pw->pw_name);
    snprintf(caller, sizeof caller, "%s", pw->pw_name);

    load(US_CONF, 0, a, &n);
    load(US_LOCAL, 1, a, &n);

    if (argc < 2 || strcmp(argv[1], "list") == 0 || strcmp(argv[1], "-h") == 0 ||
        strcmp(argv[1], "--help") == 0) {
        list(a, n);
        return 0;
    }

    /* the desktop user, or root */
    if (ruid != 0) {
        FILE *f;
        char du[64] = "";
        if (!list_ok(US_DESKTOP_USER, 0) || (f = fopen(US_DESKTOP_USER, "r")) == NULL)
            die("%s: cannot read it", US_DESKTOP_USER);
        if (fgets(du, sizeof du, f) == NULL)
            du[0] = '\0';
        fclose(f);
        du[strcspn(du, "\r\n")] = '\0';
        if (strcmp(du, caller) != 0)
            die("only the desktop user (%s) may use it, not %s", du[0] ? du : "none recorded", caller);
    }

    for (i = 0; i < n; i++)
        if (strcmp(a[i].name, argv[1]) == 0)
            x = &a[i];
    if (x == NULL)
        die("no action '%s' -- `user-service` lists them", argv[1]);
    if (argc < 3)
        die("%s needs one of: %s", x->name, x->allow);
    if (argc - 2 > MAX_ARGS)
        die("more than %d arguments", MAX_ARGS);
    for (i = 2; i < argc; i++)
        if (!arg_ok(argv[i]))
            die("argument %d: only letters, digits, space and ._%%:+=@,- (no / and no shell"
                " characters), at most %d long -- a password: let the tool ask for it", i - 1, MAX_ARG);
    if (!allowed(x->allow, argv[2]))
        die("%s %s is not allowed -- %s takes: %s", x->name, argv[2], x->name, x->allow);
    script_ok(x->path, ruid, real);

    /* root, fully: no group of the caller's stays */
    if (setgroups(0, NULL) != 0 || setgid(0) != 0 || setuid(0) != 0 ||
        getuid() != 0 || geteuid() != 0 || getgid() != 0 || getegid() != 0)
        die("cannot become root -- is it installed setuid root? (the systemtools step does it)");

    for (i = 0; i < 5; i++) {
        const char *v = kept(keep_names[i]);
        keep_vals[i] = v ? strdup(v) : NULL;
    }
    if (clearenv() != 0)
        die("cannot clear the environment");
    setenv("PATH", "/usr/sbin:/usr/bin:/sbin:/bin", 1);
    setenv("HOME", "/root", 1);
    setenv("USER", "root", 1);
    setenv("LOGNAME", "root", 1);
    setenv("SHELL", "/bin/sh", 1);
    setenv("USER_SERVICE_CALLER", caller, 1);
    for (i = 0; i < 5; i++)
        if (keep_vals[i])
            setenv(keep_names[i], keep_vals[i], 1);

    umask(022);
    if (chdir("/") != 0)
        die("cannot change to /");
    maxfd = sysconf(_SC_OPEN_MAX);
    if (maxfd < 0 || maxfd > 65536)
        maxfd = 65536;
    for (fd = 3; fd < maxfd; fd++)
        close(fd);

    /* who, the action, its first argument -- never the rest (a Wi-Fi key) */
    snprintf(logargs, sizeof logargs, "%s", argv[2]);
    openlog("user-service", LOG_PID, LOG_AUTHPRIV);
    syslog(LOG_NOTICE, "%s: %s %s", caller, x->name, logargs);
    closelog();

    nargv[0] = real;
    for (i = 2; i < argc; i++)
        nargv[i - 1] = argv[i];
    nargv[argc - 1] = NULL;
    execv(real, nargv);
    die("cannot run %s: %s", real, strerror(errno));
    return 1;
}
