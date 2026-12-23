# lfs-pkgusr

Build and maintain an LFS/BLFS system where **every package is owned by its own
user**.

> **100% vibecode, but tested.** Prompted into existence rather than hand
> written. Every fix carries a regression test. It builds my own system —
> read it before you point it at yours.

---

## What it does

Each package gets an unprivileged user that owns the files it installs.

- You always know which package installed which file.
- Removing a package is removing that user's files.
- A broken build cannot overwrite another package's files.

Directories shared by several packages are handled by **collector groups**
(`<prefix>_<owner>`), so a package may install into another's directory without
owning it. `lfs-helper export-groups` saves them for the next build: only
what the system carries (`--stale` lists older decisions it does not).
A decision for a versioned folder (`perl5/5.44`) also covers its newer
versions (`perl5/5.46`), unless both exist and belong to different packages.

Works **offline** from a downloaded copy of the books.

---

## The tools

| Tool | Runs | Does |
|---|---|---|
| `lfs` | host | Drives the whole build, chapters 1-10 |
| `lfs-helper` | inside the chroot | Builds each package as its user (bash, no Python needed) |
| `packagemanager` | built system | Installs and updates packages |
| `usermanager` | built system | The application accounts (`u_*`): their setup, launchers and shared directories |
| `blfs` | built system | Reads the BLFS book, generates install scripts |
| `lfs-sysvbook` | host | Grafts SysV init onto a systemd-only LFS book |
| `lfs-phases` | everywhere | The runner every generated install script sources |
| `lfs-kernel` | booted system or chroot | Build, install and verify a kernel, its firmware and its headers |
| `lfs-backup` | old and new system | Carries your configuration and data across a reinstall |

---

## Install

```sh
make install                        # to /usr
make install PREFIX=/usr/local
make install DESTDIR=/mnt/lfs       # into a tree, not the running system
make uninstall
```

`/usr` is the default: the chroot invokes these by name, and
`packagemanager` runs `lfs-helper pm-install` for installs.

Installs the tools, their man pages (`man lfs-helper`, made from each
tool's `--help`), the guides as pages (`man lfs-pkgusr`: this README, the
quick build; `man lfs-pkgusr-build`: BUILD.md, step by step), the stack
files, `kernel.conf` and the completion script. An edited `kernel.conf` is merged: your values stay, new keys and
comments arrive, the old file is kept as `.bak`.

**Requires:** Python 3.9+, bash, coreutils, tar. Book parsing needs
`beautifulsoup4` and `requests`.

---

## Build a system

**Read [BUILD.md](BUILD.md).** It walks the whole thing, host to desktop, and
says at each step what to configure first. The short form:

```sh
lfs build-system session      # the interview: partition, prefixes, locale, login
lfs run                       # everything up to the chroot, then enter it
lfs-helper build-all          # inside: chapters 7-9
packagemanager bootstrap --run   # wget, Python modules, BLFS book, certificates
packagemanager stack list       # the stacks there are
packagemanager stack system --run -k  # everything: sway, network, base, services, apps, tools, diag, dev, vision
lfs-kernel --run              # the kernel, from /etc/pkgusr/kernel.conf
```

`lfs run` and `build-all` continue from wherever they stopped. Run them again
after a reboot, a failure, or a cancel.

An entry can carry `when="<shell>"`: it is built only where that command
succeeds. `btrfs-progs` in base.stack is built on btrfs machines only.

A stack can read its packages from another book. `from-book svn` in a stack
file puts every book entry below it on the development book. Dependencies
outside the stack stay on the default book. `packagemanager stack <name>
--avoided` lists what the stack never builds; the plan shows only the count.

| Command | Does |
|---|---|
| `lfs build-system next` | What is done, what comes next |
| `lfs build-system list` | Every step and its state |
| `lfs build-system snapshot save <name> --run` | Save the build |
| `lfs build-system snapshot restore <name> --run` | Put it back |
| `lfs build-system restart --run` | Delete it all and start over |

### A new system

On a new partition:

```sh
mkfs.ext4 /dev/<part>               # or mkfs.btrfs; the tools never format
lfs books                           # pick the book
lfs build-system set-book 13.1-sysv
lfs build-system session            # partition, mount, settings
lfs build-system run
```

On a partition that held a build:

```sh
lfs build-system session
lfs build-system chroot unmount --run
lfs build-system restart --run      # keeps the tarballs in $LFS/sources
lfs build-system run
```

`restart` refuses while anything is mounted inside `$LFS`.

Your own machine again, from a backup of the old one:

```sh
lfs-backup uncovered                 # old system: what the backup would leave behind
lfs-backup create --run              # old system: configs + collector-group export
# copy the archive to /mnt/lfs/root, then in the chroot:
lfs-helper setup-system --run        # accounts, restore, merge, tools, kernel, every stack
```

All of it from the host, timed, in one command: `time lfs run --setup-system`.
It asks every question first (the passwords, hashed at once), builds, enters
the chroot, runs `setup-system --run` there, and leaves with its exit code.
Your backup is copied in on every entry: the newest `lfs-backup-*.tar.gz`
in `/root` (where `lfs-backup create` puts it), or what
`lfs config backup_archive <file or folder>` names (`none`: no backup).
Found nothing, `--setup-system` asks before the build.

It asks for the passwords first, then runs unattended:
- Before the build only what it reads comes back (`tools`, `build`, `dev`, `boot`, `network`); the rest after it, so no package finds your file in its way.
- The merge takes the backup's files. `/etc/fstab` gets the backup's mounts; `/` and swap stay. The account databases stay `.new` (`--ask`: one by one).
- The kernel goes to `ESP_CHROOT` in `kernel.conf` (default: the host's directory + `-dev`, e.g. `EFI/NimGnu-dev`).
- An account left without a password ("enter = later") gets a fat reminder at the end.
- Your account gets uid and gid 1000 (`main_uid=` in `packagemanager.conf`), so partitions both systems mount read the same.

It stops at a failure; run the same command again after fixing it. Done steps
are skipped. `lfs-helper setup-system -h` lists the steps and the bootloader.

Where it is, from a second terminal: `lfs-helper setup-system` (no `--run`)
marks the running step and shows step 7 per stack: entries done, failed and
left; the packages they pull in (dependencies too); the entry being built and
its place in its plan. The table alone: `packagemanager stack system --overview`.

At the end it checks the result: `lfs-helper health` (passwords, your uid,
devices, kernel and boot entry, fstab's `/`, failed entries, collector groups,
dev hubs, `.new` files).

An account made with another number: `lfs-helper renumber-user` shows what
changes per disk, `--run` does it (as root, the account logged out; never
`/mnt/lfs`). Run it on each system.

The archive also carries each application account's whole home (`[app:homes]`:
logins, mail, settings; not caches). Each comes back into the account of the
same name once the stacks made it; a program already used here is left alone.

A data partition survives the reinstall. Its fstab lines come back with
`merge` (`m`), which also makes their mount points; links in your home
(`~/bin -> Data/bin/`) come back as links (`[user:links]`).
Close the browsers before `create`.

Your boot scripts come back once the whole system has built: your own are
created, one that differs from the package's is asked about in the merge.
So do the directories no package makes (`/etc/sysconfig/wpa_supplicant/`).

Swap: `lfs_swap` is a partition (`/dev/nvme0n1p3`), `lfs_swapfile` a size
(`16G`). No swap partition? `lfs config lfs_swapfile 16G` (or answer the
session question). `session --run` makes the file on the root filesystem and uses it
for the build; the built system's fstab and boot scripts switch it on. On
btrfs it lives in its own subvolume, `/swap/swapfile`. `restart` keeps it.

---

## SysV on LFS 13.0+

LFS dropped the SysV edition with 13.0. `lfs-sysvbook` grafts the SysV
flavour of the last SysV book (12.4) onto a new systemd release and stores
the result as a normal book:

```sh
lfs fetch 12.4                # donor: the last SysV book
lfs fetch 13.1-systemd        # target: the newest stable release
lfs-sysvbook make             # -> 13.1-sysv (book + wget-list + md5sums)
lfs-sysvbook check --book 13.1-sysv
lfs build-system set-book 13.1-sysv
```

Everything builds at 13.1 versions. The transplanted SysV pieces (udev from
systemd, sysvinit, sysklogd, bootscripts, chapter 9) stay pinned at the
donor's versions — those instructions are known to work. Section numbers on
transplanted pages keep the donor's numbering; the build order is by document
position and is correct.

`make` grafts onto the newest systemd book in the store; `--target` picks
another. The session screen shows which book the build uses.
`check` fails loudly if a future book layout breaks a rule.

BLFS is not grafted. On a SysV machine the systemd BLFS book is used as
written: a `systemctl` line becomes a visible skip, boot scripts come from
blfs-bootscripts. `blfs diff-init` lists pages whose configure differs
between the editions.

---

## Install scripts

A generated script is the package's variables and its commands, nothing else:

```sh
name_version="binutils-2.45"
pkg_glob="binutils-2.45.tar.*"
pkgusr_stage="cross"

build_pkg() {
mkdir -v build
cd       build
../configure --prefix=$LFS/tools ...
make
}
install_pkg() {
make install
}
test_pkg() {
make check
}

. "${PKGUSR_LIB:-lfs-phases}" && pkgusr_run "$@"
```

The last line hands over to `lfs-phases`: it finds or fetches the tarball,
unpacks it, runs each phase as its own process under `set -e`, resumes in the
build directory, and takes `all | unpack | build | test | install | configure
| update` as `$1`. Edit the functions; the rest is shared.

Tests run only with `PKGUSR_TESTS=1` and never stop the install. The runner is
found on `PATH` or through `PKGUSR_LIB`.

Scripts written by 1.13 and earlier carry their own runner and keep working;
`--regenerate` produces the new shape.

### Each build in its own cgroup and /tmp

A package user's build has its own `/tmp`, `/var/tmp` and `/dev/shm` (a
mount namespace); what it leaves there goes with it. The network stays: some
builds fetch while they build (cargo, go, meson). Off:
`build_private_tmp=no` in `/etc/pkgusr/packagemanager.conf`.

Every build runs in `/sys/fs/cgroup/builds/<account>`:

- low CPU priority: the desktop stays smooth during a `-j24` build;
- what it used is printed after it and kept in its log
  (`CPU 2h10m (13.0 cores on average), peak memory 6.2 GiB`);
- what it left running (a test suite's daemon) is stopped with it.

```sh
lfs-helper builds              # the builds running now
lfs-helper builds --pause      # freeze them; --resume goes on
```

Settings in `/etc/pkgusr/packagemanager.conf`: `build_cpu_weight=20`,
`build_memory_high=`, `build_memory_max=` (e.g. `40G`; unset by default).
Without cgroup v2 (`lfs-kernel enable cgroups`) builds run as before.

The chroot of a full run gets cgroup v2 too (`chroot prepare` and `chroot
enter` mount it); its builds are `builds/<account>-in-<id>`, and
`lfs-helper builds` on the host lists them.

---

## Use the built system

A freshly booted system has no download tool, no Python modules to read a book
with, no BLFS book and no certificates. `bootstrap` shows all five stages and
does the two that need no network:

```sh
packagemanager bootstrap        # where you are
packagemanager bootstrap --run  # wget and the Python modules, offline
```

Stages 1 and 2 come from what `get-sources` already downloaded, so they need no
network. Each module is installed as its own package user. The rest — the BLFS
book, `make-ca`, the certificate bundle — needs a working download, which is
what stages 1 and 2 buy you, so `--run` does those too. A stage whose
dependency failed is skipped, not attempted. Run it again after fixing
anything; it does only what is left.

```sh
packagemanager install <pkg> --recursive --run   # missing deps only; installed ones are left alone
packagemanager update <pkg> --run
packagemanager update onnxruntime    # a release (GitHub, NuGet, git tag): the newest; --run builds it
packagemanager install <gitpkg> --reinstall --clean --run   # git packages: no book lookup
packagemanager which-package /usr/bin/foo   # its package, and the stack entry that installed it
packagemanager stack <name> --status --full   # every entry and the programs it installed
blfs order <pkg>                     # build order, dependencies first
blfs sources <pkg>                   # download URLs
packagemanager books                 # every cached book and who reads it
packagemanager books --prune --run   # remove the ones nothing reads
```

<!-- man: packagemanager usermanager -->
### Add a package or an account

One book package, now: `packagemanager install <name> --run` (with its
missing dependencies). To keep something in a plan, write a stack of your
own. `make install` never touches a stack file it did not ship.

```
# /etc/pkgusr/stacks/mine.stack
include avoid
book   htop
git    foo  url=https://github.com/me/foo ref=latest prog=foo \
            build="meson setup build --prefix=/usr; ninja -C build" \
            install="ninja -C build install"
tar    bar  url=https://example.org/bar-{version}.tar.gz pkg=bar-{version}.tar.gz prog=bar
app    foo  share=display,audio dir=yes run=foo
```

```sh
packagemanager stack mine                 # what a run would do
packagemanager stack mine --run           # build it; a re-run skips what is done
packagemanager stack mine --status --full # each entry and what it installed
packagemanager remove foo --run           # take one away again
```

| Line or option | Means |
|---|---|
| `book <name>` | A BLFS page, with its dependencies. `deps=required`: no recommended ones |
| `git <name> url= ref=` | A repository. `ref=`: a branch, a tag, `latest` (newest release tag), `latest:1.*` (within a series) |
| `tar <name> url= pkg=` | A release archive. `{version}` in both: the newest release |
| `build=`, `install=` | Its commands, `;` between them. Default `make all`, `make PREFIX=/usr install` |
| `prog=`, `have=` | How it is seen as installed: a program, or a file |
| `needs=` | Book packages built before it |
| `expect=` | A command that must succeed afterwards |
| `app <account> ...` | An application account for the program above it (see Application users, lfs-pkgusr(7)) |

Each `book`, `git` and `tar` line becomes its own package user, `p_<name>`.
An `app` line makes `u_<account>` with a launcher `~/bin/<name>`. The
stacks that ship (`apps.stack`, `media.stack`, ...) are examples of every
kind.

### Programs you develop yourself

You work in your own checkout. A bare copy in `/srv/git` is what gets installed.

New project, once:

```sh
packagemanager dev swas --hub ~/Git/SwAS --run   # as root; ~ = your desktop user
```

It creates `/srv/git/SwAS.git`, adds the remote `local` to your checkout, and
builds `p_swas` from it. Your home stays closed to package users.

Update, every time:

```sh
git commit -am "..."         # in ~/Git/SwAS, as you
git push local main
packagemanager update swas --run
```

Rename a package (account, home, script, stack entry, records):

```sh
packagemanager rename minibrowser browser --run
```

`packagemanager dev` shows per project: installed commit, pushed commit,
unpushed commits, uncommitted files. Only pushed commits are ever installed.

On a new system: `lfs-backup` carries `dev-sources.conf` and the hubs in
`/srv/git` (push first). Then `packagemanager dev --setup --run` sets every
project up again, and clones a missing checkout from its hub. Without hub
and checkout it clones from the stack's `url=`. Until then builds use `url=`.

Stacks:

```sh
packagemanager stack list                # the stacks: DONE, UPDATES, DESCRIPTION
packagemanager stack show <name>         # its entries: INSTALLED, AVAILABLE, SOURCE, STATE
packagemanager stack status <name>       # how far it has got, what is next
packagemanager stack build <name> --run  # build what is not installed
packagemanager stack update <name>       # what has a newer version: one table, one summary; --run builds them
packagemanager list                      # every package, same columns as stack show
packagemanager info <name>               # one package: state, newest version and its source, stacks, deps
```

`stack update` judges the stack's entries and the book packages they pulled
in (`dep` rows). Every package on the system, LFS core included:
`packagemanager update`.

`lfs update` compares the LFS packages with the book the system was built
from -- a stable book does not change, so it finds nothing until you pick a
newer one (`lfs update --book <version>`).

Nothing is pinned: a git entry follows the newest stable release tag
(`ref=latest`, or `ref=latest:release-3.*` within one series;
`{pc:vulkan}` in the glob is the installed version of that pkg-config
module). A tarball follows the newest release on GitHub, NuGet or a plain
download directory (`url=.../libnftnl-{version}.tar.xz`). A build takes
the newest once; `update` takes a newer one; the stack file is never edited.

An update never breaks what links against it. When the new version renames
a library (woff2 1.0.2 -> 1.0.3), the old one stays while anything loads
it, the packages that load it are rebuilt in the same run, then the old
library goes. The dry run says who links each package (`--no-follow`
skips the rebuilds; the old library then stays).

```
packagemanager links <pkg>            # what its files load, what loads them
packagemanager links <pkg> --tree     # and so on, upwards (--down: downwards)
packagemanager links --all            # the whole system as one tree (--up: from the bottom)
packagemanager deps <pkg> --reverse   # who relies on it: page, build, run time
```

Read from the files themselves (SONAME / NEEDED), not from a book.
`packagemanager rebuild-needed` finds what is still left (a gone library,
modules of an older python or perl); `--run` rebuilds it.

Built before something it can use: `packagemanager late-deps` lists the
packages configured before an optional or recommended dependency arrived
(they were built without that feature). Where an order exists it says
which stack line to move; where the dependency needs the package itself (a
cycle) only a second build helps. `late-deps --rebuild --run` rebuilds
them in dependency order.

Old files: `update` removes what the previous version installed and the new
one no longer does. Nothing is deleted on a guess -- the files are set
aside, the install runs again, and only what it does not put back goes;
configs, other packages' files and libraries something still uses stay.
`--no-clean` keeps them, and so does a clean that could not finish; both
are recorded, and `packagemanager clean-old --run` cleans those packages
(no download, no compile). `clean-old <pkg>` cleans one updated earlier.

`show` asks git remotes and release sites (GitHub, NuGet, download
directories) what is newest;
`--offline` does not. STATE is one of: current, update available, not
installed, installed (nothing to compare with), newer than book, not in
book, done / not run (config steps). `build` never updates; `update` takes
newer book versions and releases, and says which git packages are behind.
`--keep-going` (`-k`) goes on past a failed entry and lists every failure at
the end, so one run shows all problems. On SysV, the plan adds a systemd switch
the SysV (svn) book's page has and the systemd page lacks, before building.

### Application users

Separate from package users. An account a program **runs as**, so a browser
cannot read your files. Every one is declared in a stack, as an `app` line
after the package whose program it runs; the stack makes the account there,
once the program exists:

```
book   libreoffice
app    libreoffice  share=display dir=yes run=libreoffice icon=-
app    browser      name=google share=display,audio dir=yes run="browser-mini https://www.google.com/search?q={} --download-dir ~/Shared"
```

| Option | Does |
|---|---|
| `share=` | What it may reach of your session: `display`, `audio`, `camera`. `slim` = display, `full` = all three |
| `dir=yes` | `/home/Shared/<Account>`, linked as `~/Shared` in both homes |
| `run=` | The command; `{}` is what you type |
| `name=` | The launcher (`~/bin/<name>` and a menu entry); default the account |
| `sandbox=no` | Run it without its own namespaces (default: with) |
| `net=no` | No network in its sandbox (LibreOffice, tesseract) |
| `memory=4G` | The most its programs may use together |
| `cpu=200%` | At most two cores (`50%`: half of one) |
| `desktop=`, `launcher=`, `groups=`, `icon=`, `setup=` | See the header of `apps.stack` |

Each program runs in namespaces of its own (`app-sandbox`, bubblewrap):

- its own `/tmp`, `/var/tmp` and `/dev/shm`, holding only what is shared with
  the account: your session's sockets (display, sound, the player) and the
  files you open with it;
- the system read-only; writable: its home and its `/home/Shared/<Account>`;
- only its own processes, its own System V IPC;
- no network with `net=no`.

Each account's programs run in a cgroup of their own,
`/sys/fs/cgroup/apps/<account>`: the launcher's `su` is moved there when it
starts. `appctl` shows what each account uses, and ends, pauses or resumes
one as a whole:

```sh
appctl                  # every account: programs, memory, CPU, limits
appctl pause youtube    # nothing of it runs until resume
appctl resume youtube
appctl stop youtube     # end all its programs
```

`app-sandbox --show u_<account>` says what one gets. `app_sandbox=no` in
`/etc/pkgusr/packagemanager.conf` turns it off for every account. Without
bwrap the program runs as before and says so.

`job` runs one command in a cgroup of its own, and in namespaces if asked:

```sh
job backup -- rsync -a /home/ /mnt/data/home/    # /sys/fs/cgroup/jobs/backup
job backup --memory 2G --cpu 200% -- rsync ...    # with limits
job sandboxed --no-net --own-tmp -- ./script      # no network, its own /tmp
job                                               # what runs; job stop|pause|resume <name>
```

It stays in your terminal and its group goes when it ends. Root's jobs go
to `/sys/fs/cgroup/jobs`. As yourself, a job goes to your own tree,
`/sys/fs/cgroup/user/<you>/jobs`: the app-users step hands you that tree,
and your login runs in it. No root needed; `--no-net` and `--own-tmp` work
too.

`isolation` (from `systemtools`) shows what is in use: the cgroups (builds,
background work) with their programs, memory, CPU and limits; the programs
in namespaces of their own, by set, with who made them; and the kernel's
settings. `isolation <pid|name>` shows one program. As root it sees every
account.

The browser's accounts are in `sway.stack`, mpv's in `media.stack`,
LibreOffice's and Claws Mail's in `apps.stack`. One line per launcher; an
account with several launchers has several lines.
`packagemanager stack base --only app-users --run` does what they share
(su without a password, the session group, the shell variables) and
re-applies every account. `app-users.conf` ships empty; old lines in it
still work. `usermanager create <name> --access ... --launcher` makes
one by hand, to try something out. Application accounts are never in
`install`.

Your runtime dir is `0710`: an account can enter it, not list it. Each socket
has its own group: `<prefix>share-display` on `wayland-N`,
`<prefix>share-audio` on `pipewire-0` and `pulse/native`; camera is the
`video` group. The account gets only what its line names. Its own
`XDG_RUNTIME_DIR` is `/tmp/runtime-<account>`. The sway IPC socket and your
session bus are never shared. `exec xdg-runtime-share` in your sway config
applies the groups at each login. Log out and in once after the first setup.

A file you pass to a launcher is copied to `/tmp/open-<account>/` (yours,
read-only for the account) and the copy is opened:
`browser-mini Documents/page.html` works. Relative images of a page are not
copied; put such a page in `~/Shared`. Copies are removed after a day.

One player: `mpv-extended` (media.stack). It is yours: add
`exec mpv-extended -b` to your sway config. A file or URL you open joins its
playlist. The accounts with `share=player` (youtube, dokus, mpv) push http(s)
links into it through group `<prefix>share-player`; they cannot quit or show
it. `/etc/profile.d/xdg-runtime-share.sh` sets `MPVX_USER`, `MPVX_SHARE` and
`MPVX_GROUP`. To build it from your checkout:
`packagemanager dev mpv-extended --hub ~/Git/mpv-extended --run`.

Signal: `signal` runs Signal Desktop as `u_signal` (apps.stack). Signal has
no web version; the step installs Signal's own AppImage, signature checked,
and it updates itself from there.

Private sessions: `private-big`, `private-mini` (menu or `~/bin`) and
`private <command>` run as `u_private` in a fresh home in memory, removed
when the program ends -- no cache, cookies or history. Any `app` line gets
that with `private=yes`.

A launcher is never named like a system command it does not run (`~/bin`
comes first in `PATH`, from `/etc/profile.d/zz-home-bin.sh`): such a name is
refused, and an old launcher of that name is removed. A directory your
`~/.bash_profile` puts in front hides them; `lfs-helper health` names it.
Keep your own scripts elsewhere (`~/Data/bin`): `~/bin` is rewritten. The git site's launcher is `git-nimbin`, not `git`.

A launcher's output can be piped: `image_to_text | wl-copy` reads a screen
region you pick (tesseract, as `u_tesseract`, from `vision.stack`) and puts
the text in your clipboard. Languages: `machine.conf` `[tesseract]`.

Undoing them (take the `app` line out first):

| Command | Removes |
|---|---|
| `usermanager remove-launcher <name> --run` | one launcher, its menu entry and icon |
| `usermanager delete <account> --run` | the account; its home is archived to `/root` first |
| `usermanager purge --run` | all of them, plus the session group, the profile fragments and the PAM wiring |

A home with a browser profile in it is archived to `/root/u_<name>-home-<date>.tar.gz`
(0600) before the account goes — logins, cookies and downloads that nothing
else can give back. A home that was never used is not archived. Drop the
archives when you no longer want them: `rm /root/u_*-home-*.tar.gz`.

Each is a dry run without `--run`. `$SHARED_*` comes from
`/etc/profile.d/shared-dirs.sh`. `/etc/profile.d` is read by **login** shells
only, so a terminal opened inside your session shows what it inherited at
login. The step also sources the fragment from `/etc/bashrc`; any shell can
refresh itself with `. /etc/profile.d/shared-dirs.sh`, which also drops the
variables whose directory is gone.

### Networking

`packagemanager network` is the one report: every interface with its state
and address, the `/etc/sysconfig/ifconfig.<iface>` file that belongs to it
(or the absence of one), whether it comes up at boot, which daemons are
running, where the wpa service looks for its configuration, and whether the
`network` script is linked into a runlevel at all. Read-only.

dhcpcd has no init script of its own — BLFS ships none, and the `dhcpcd` in
blfs-bootscripts is an **ifup service**, not a daemon you enable. It runs
only because an interface's file says `SERVICE="dhcpcd"` (or because the wpa
service hands off to it). So "dhcpcd does not start at boot" is always a
question about those files and the `network` service.

### Wireless

`packagemanager stack network --only net-wifi --run` reports what a wireless
link still needs and, with `WRITE=yes` in
`/etc/pkgusr/stacks/net-wifi.conf`, writes the parts that hold no secret: an
`/etc/sysconfig/ifconfig.<iface>` per wireless interface, and a udev rule
that gives a USB adapter the same name in every port. `PREFER` names the
interfaces best first — the first one present gets the low route metric, so
an external antenna is used while it is plugged in. The wpa_supplicant
config is never written (it holds your passphrase), but an existing one is
copied to a new interface when `COPY_WPA=yes`. A profile of yours
(`ifconfig.wlan0` with `IFACE="wlp194s0"` in it) counts for that card, and a
group a config names for its control socket is created.

`wifi` (from `systemtools`) joins one network by its name (root through
`user-service`, below):

```sh
wifi new [name]          # asks for what is not given; stores the derived key (0600)
wifi connect <name|nr>   # every step on its own line: card on, join, address, router, name, internet
wifi list | scan | active | disconnect | down | remove <name|nr>
```

A failed step asks: retry, wait until online, keep the router connection
without internet (exit 2), or disconnect. Without a terminal nothing is asked.

One file per network in `/etc/sysconfig/wpa_supplicant/`: `wifi_0001`,
`wifi_0002`, ... (`wifi list` shows the numbers); the name is inside, so any
name works. Files named after their network are renumbered by the first
`wifi` run. Settings
(`WIFI_IFACE`, `WIFI_MODULE`, `WIFI_PING`, ...) go in `/etc/sysconfig/wifi`.

### Screens and cursor

`mirror` (from `systemtools`) shows one screen full screen on another, on
workspace 10 there (`MIRROR_WORKSPACE=<n>`; empty: where it lands), and the
keyboard stays on yours:

```sh
mirror                  # the laptop's screen on the other one
mirror eDP-1 HDMI-A-1   # by name (mirror list)
mirror region           # a part you draw with the mouse
mirror off
```

`cursor 48`, `cursor +`, `cursor -`, `cursor reset`: the cursor size, for
every program and account. One setting (`/etc/sysconfig/cursor`) is read at
every login, before sway, and by GTK; sway changes at once, other programs
when they start again. Root's password is asked once; then the setting is the
desktop user's.

`make_beep [length] [pause] [repeat]` plays a warm warning sound (seconds;
defaults 0.35 0.15 3), for the desktop user, root and every account that
reaches the sound server: `make; make_beep`.

### The system tools: `<name>_tools`

All of the above come from `stacks/systemtools/`. The command that lists
them is named after the system, from
`collector_prefix` in `/etc/pkgusr/packagemanager.conf`: `nimgnu_tools` on
nimgnu. It lists every tool with what it does; `nimgnu_tools <name>` shows
how to use one. `make install` does not install them; it names the ones that
changed. Then: `packagemanager stack base --only systemtools --run`.

### Root for your tools: `user-service`

`microphone enable`, `webcam start`, `wifi connect`, `cursor 48`: run them
as yourself. What needs root asks `user-service`, a small setuid program
(`4750 root:<you>`: nobody else can run it). `user-service` alone lists what
it may run.

- The list is root's: `/etc/pkgusr/user-service.conf` (written by the
  systemtools step), your own lines in `/etc/pkgusr/user-service.local`.
  A list, or a directory above it, that others can change is not read.
- Only listed actions with an allowed first argument run. Arguments are
  letters, digits, space and `._%:+=@,-`: no `/`, no shell characters
  (a Wi-Fi password: let `wifi new` ask for it).
- The script must be root's or the package user's the list names
  (`owner`), changeable by its owner only, in directories only root can
  change; never yours.
- It runs with a new environment (fixed `PATH`, `USER_SERVICE_CALLER` = you),
  without a shell; each call goes to syslog (no passwords).

---

### LEDs that stay off

`/etc/sysconfig/leds` lists LEDs from `/sys/class/leds` (default: the ThinkPad
lid dot, `tpacpi::lid_logo_dot`). The services stack's `leds` step switches
them off at every boot and after a resume. Edit the list, then:
`packagemanager stack services --only leds --run`.

### Battery and CPU: syswatch

`syswatch` (from `systemtools`, a boot service of the services stack) does what
the bar should not have to:

- warns at `ALERT_LEVELS` (default 30 20 10 5 %), once each on the way down;
- at `CRITICAL` (1 %) runs `CRITICAL_ACTION` (hibernate; poweroff where it
  cannot) after 60 s, unless the cable goes in;
- writes `/run/syswatch/battery` and `/run/syswatch/cpu` for the bar.

Warnings go to swbr's FIFO. Settings: `/etc/sysconfig/syswatch`, then
`/etc/rc.d/init.d/syswatch reload`. Typed, `syswatch` shows what the service
measured; `syswatch --foreground` runs the watcher in the terminal, and only
while the service is stopped.

### Power

| When | What happens | Change it |
|---|---|---|
| Lid closed | suspend (the RAM stays powered) | `lid off` keeps working, `lid on` back; every boot starts `on` |
| Battery at 1 % | hibernate after 60 s, unless the cable goes in; poweroff where hibernation cannot work | `CRITICAL_ACTION` in `/etc/sysconfig/syswatch` |
| Power button | nothing | — |
| Idle | nothing; swayidle in your sway config can switch the screen off | your sway config |

By hand, without root (members of `<collector_prefix>_power`): `zzz`
suspends, `zzz hibernate` hibernates, `zzz status` says what works and why
not; `poweroff` and `reboot`.

acpid is the one place that reacts. elogind is told to leave the lid and the
keys alone (`/etc/elogind/logind.conf.d/50-lfs-pkgusr.conf`), so a closed lid
suspends once.

Hibernation needs three things, and `zzz status` checks them:

1. the kernel: `lfs-kernel enable hibernate`, then a build;
2. swap for what is in use: the swap file, `lfs config lfs_swapfile 32G`
   before the session makes it;
3. `resume=` in the boot entry: written with the kernel. After the swap file
   was made again: `lfs-kernel boot-entry --run`. It also sets `resume=` in
   a `menuentry` of `refind.conf` that loads this kernel (those boot with
   their own options line; a copy is kept as `refind.conf.bak`).

More than one system on the disk: the power-on must boot the one that
hibernated — `default_selection` naming its entry, or `+` (the last one
booted). `zzz status` warns when the default boots another system. Never boot
the other system while one is hibernated: both mount the data partition.

`zzz status` (as root) also checks `resume_offset=` against the swap file and
shows the last hibernations from the log, with a line when one did not come
back.

When waking from hibernation fails:

- `zzz test` writes the image and reads it back at once, without the
  power-off. Back: the drivers are fine, and the problem is the power-on.
- `zzz hibernate shutdown` powers off plainly instead of the firmware's own
  way.
- After a black screen, wait a minute before the power button. Then
  `grep 'zzz:' /var/log/sys.log`: a `back` line means the system woke and
  only the picture was missing.

After any wake, syswatch sets a wireless interface the wake took down back
up (the MT7925 driver loses it after hibernation). It logs `woke after ...`
and `up again`.

### Your login account

Created with `users` only. The sway stack's `sway-session` step adds
`DESKTOP_GROUPS` (default `video audio`): backlight and cameras, sound.
Log out and in again afterwards.

## Services

SysV, so a service is an init script in `/etc/rc.d/init.d` plus S/K symlinks
in `/etc/rc.d/rc<N>.d`. **Starting is not enabling** — `start` runs the script
now, whatever the links say.

```sh
packagemanager service                     # what exists, at boot, running
packagemanager service sshd start          # now, enabled or not
packagemanager service sshd enable         # at boot, without starting it
packagemanager service sshd disable        # boot only; it keeps running
```

`disable` records the links it removed, so `enable` puts back exactly what was
there — the priority number lives in the blfs-bootscripts Makefile and is the
one thing that cannot be worked out again. With no record, the runlevels come
from the script's own `Default-Start`. `status` exits 0 when running, 3 when
not, so it works in an `if`.

The scripts themselves come from blfs-bootscripts, one `make install-<target>`
per service. `packagemanager stack services --only bootscripts --run` installs
the ones whose package is here and whose script is not, from the mapping in
`/etc/pkgusr/stacks/bootscripts.conf`.

Mount points: every one `/etc/fstab` names is made by the services stack
(`cfg mountpoints`); inside a home it belongs to that user. It also reports
what would stop the boot: a disk that is not there, a type the kernel lacks,
a swap file `swapon -a` reaches before it is mounted. Run it alone:
`packagemanager stack services --only mountpoints --run`.

Not started at boot here: **bluetooth** and **sshd** (`boot` column of
bootscripts.conf: `no`), and **Wi-Fi** (`ONBOOT=no` in net-wifi.conf). Start
them yourself: `packagemanager service bluetooth start`, `ifup <iface>`. To
start one at boot after all, set `yes`, then `packagemanager service <name>
enable`.

Sound: `/etc/sysconfig/audio` says `AUDIO=alsa` (no server, the default),
`pipewire` or `pulse` — asked by `lfs build-system session` (`lfs config
audio`) and written into the built system. pipewire and pulseaudio stay installed for the apps
that link them; nothing starts at boot. `exec audio` in the sway
config starts what `AUDIO` names; `audio pulse` once for an app that
needs it.

Sound from several programs or accounts at once needs a server: with plain
ALSA the first program holds the card. Switch:

    AUDIO=pulse packagemanager stack sway --only sway-session --run

`pulse` is pipewire with its PulseAudio side (browsers need it). The step
makes the server ALSA's default too: it links pipewire's ALSA config into
`/etc/alsa/conf.d` and turns a `pcm.!default`/`ctl.!default` in
`/etc/asound.conf` into comments (`AUDIO=alsa` brings them back). Accounts
need `share=audio`. `audio` starts your servers (`audio stop`, `audio
status`; their logs: `$XDG_RUNTIME_DIR/audio/`). The internal mic:
`microphone enable` loads it and makes it the server's default source;
`microphone volume 80%`, `microphone test` (with its level bar).
`pulsemixer` (sway stack) is the mixer then, in the terminal: every
program's stream, the cards' profiles, the default devices (`wpctl status`
too). `alsamixer -c <card>` only reaches the hardware.

Lid, battery and sleeping: see Power, above.

---

## When ownership starts

Book 7.6 creates `/etc/passwd`. Before that no name resolves, so ownership has
no meaning and nothing tries to set it.

`init-ownership` is a step in the build, right after `init-files` (book 7.6).
It creates the install group, sets the install directories, gives package users
to everything already built, and adopts it. From there on every install is owned
by the package that made it.

```sh
lfs-helper establish-ownership      # by hand, or to check whether it happened
```

---

## Repair

Everything is dry-run by default. `--run` applies.

| Command | Fixes |
|---|---|
| `lfs-helper check-toolchain` | Can the compiler build anything? |
| `lfs-helper fix-ownership --run` | Give each package its files |
| `lfs-helper fix-orphans --run` | Files whose owner does not exist |
| `lfs-helper which-package <path>` | Which package installed this |
| `lfs-helper manifests` | What each package installed |
| `lfs-helper sort-users --run` | Sort passwd and group by id |
| `lfs-helper setid [--run]` | Setuid/setgid bits the build refused (`su`, `passwd`, ...) |
| `lfs-backup create --run` | Back up the files in `/etc/pkgusr/backup.conf` (modes, owners) |
| `lfs-backup uncovered` | What the config leaves behind (homes, `/etc`): check before a reinstall |
| `lfs-backup restore <archive> [--skip accounts,ssh] [--run]` | Put them on a new system: creates missing files, writes `.new` for the rest |
| `lfs-backup plan <archive> [file]` | A restore plan to edit: skip files, or send them elsewhere |
| `lfs-backup restore <archive> --plan <file> [--run]` | Restore by that plan |
| `lfs-backup restore <archive> --missing-only [--make-dirs] [--run]` | A later pass: adds what is missing, offers what waited for its directory; `--make-dirs` once the system is built |
| `lfs-backup restore <archive> --account old=new [--run]` | Application data of a renamed account (`bard=gemini`) |
| `lfs-helper clean-tmp [--run]` | Remove what builds left in `/tmp` and `/var/tmp` (builds clean up after themselves now) |
| `lfs-backup merged [--diff]` | What the merges did: files the backup replaced (yours kept beside), fstab merged, `.new` left |
| `lfs-backup merge <archive>` | Go through the `.new` files: diff, keep live, take backup, or edit. fstab: `m` takes the backup's mounts, `/` and swap stay |
| `lfs-backup merge <archive> --auto` | The same without questions: take every `.new`, fstab as `m`; the account databases stay `.new` |
| `lfs-backup clean <archive> [--run]` | Remove those `.new` files after merging (edited ones are kept) |

---

## Names and places

Lost track of what is set and where it lives? One screen, read-only:

```sh
packagemanager overview      # same as: lfs overview, blfs overview
```

Three kinds of account share one passwd file, so each carries a prefix.
Without one a package called `man` or `news` collides with a real account.

**One account, one prefix — its own.**

| Thing | Looks like | Lives in |
|---|---|---|
| package user | `p_gcc` | `/usr/src/pkgusr/p_gcc` |
| config-step user | `cfg_bootscripts` | `/usr/src/cfg/cfg_bootscripts` |
| application user | `u_firefox` | `/usr/src/u_firefox` |

There is no `tmp_` and no `init_`. A temporary step is the same package
chapter 8 rebuilds, so it is built as that package's user. An init step owns no
files and gets no account.

Prefixes and locations are set once, in `lfs build-system session`.

Sources, build trees and state are three different things:

| Directory | Job |
|---|---|
| `$LFS/sources` | downloaded tarballs, never written by a build |
| `<package home>/src` | where that package unpacks and builds, owned by its user |
| `$LFS/build` | scratch for steps with no account. Deleted whole |

Everything the build knows about the tree lives in `/usr/src/lfs-pkgusr`,
beside the accounts it describes:

| | |
|---|---|
| `scripts/` | one shell script per build step |
| `manifests/` | what each package installed |
| `logs/` | one log per step, plus `verify.log` |
| `progress/` | what has been built, and how far |
| `groups/` | collector groups |
| `config/` | settings you may edit |

## Conventions

| Range | Used for |
|---|---|
| 9998 | `lfs` build user |
| 9999 | `install` group |
| 10000+ | Package users, in build order |
| 90000+ | Collector groups |

Install directories are group-writable during the build and become sticky
(`o+t`) at the end, so packages can no longer overwrite each other.

The account roots are **not** install directories. Only root creates a home
there, so they stay `root:root 0755` — group-writable with no sticky bit would
let any package user delete another package's home.

---

## The kernel

`lfs-kernel` treats the kernel as a package: its sources live in
`/usr/src/pkgusr/p_linux/src`, its files are recorded in that account's
manifest, and `packagemanager remove linux` takes it away. Firmware is its
own package (`p_linux-firmware`) and the headers update the package that owns
`/usr/include`.

```sh
lfs-kernel list          # what kernel.org offers
lfs-kernel               # what a build would do (nothing is built)
lfs-kernel --run         # build the version in /etc/pkgusr/kernel.conf
lfs-kernel 6.12.40 --run # that version, once
lfs-kernel load ath9k_htc --boot        # load a module now and at every boot
lfs-kernel verify        # is everything installed?
lfs-kernel firmware --missing [--fix]   # firmware this machine wants and lacks
lfs-kernel status               # how far the last build got, what is installed
lfs-kernel promote --run        # the test kernel (vmlinuz_new) becomes vmlinuz; old one kept as vmlinuz_old
lfs-kernel enable --list        # hardware this tool knows by name
lfs-kernel enable ath9k-htc     # its symbols into CONFIG_SET_ATH9K_HTC, its
                                # firmware into FIRMWARE_ONLY -- kernel.conf, backed up
lfs-kernel enable thinkpad-p14s-gen6-amd   # a whole machine at once
lfs-kernel disable thinkpad-p14s-gen6-amd  # and out again
lfs-kernel check thinkpad-p14s-gen6-amd    # in use? config, drivers bound, firmware
lfs-kernel modules [text]       # what this kernel has, and what is loaded
lfs-kernel config               # where the next .config comes from
lfs-kernel config search atheros           # symbols by name or prompt
lfs-kernel config save --good   # keep the running config as a known-good one
lfs-kernel config from last-good           # build from it, not from /proc
lfs-kernel config diff          # prev-good -> last-good
```

Symbols live in groups in `kernel.conf`: `CONFIG_SET` is yours,
`CONFIG_SET_<NAME>` one per enabled name. Add your own
(`CONFIG_SET_QEMU="KVM=y KVM_AMD=m"`); delete one to drop it.

Every config the tool builds with is copied to `/etc/pkgusr/kernel-configs`,
outside the source tree, so removing the package cannot take it: the last
`CONFIG_KEEP` builds, plus
`last-good.config` and `prev-good.config` — the two that booted.
`CONFIG_FROM=last-good` starts from one of them.

Everything it does is configured in `/etc/pkgusr/kernel.conf`, which is
installed rather than generated so it can be edited first. `ESP` and
`KERNEL_NAME` together decide whether a build replaces the working kernel or
lands beside it as something to try; the tree of the last kernel known to
boot is never deleted.

The boot entry is `refind_linux.conf` beside the kernel. Its `root=` and
`resume=` name the partition by `PARTUUID=`: there is no initramfs, and the
kernel itself does not know a filesystem `UUID=`. `lfs-kernel boot-entry`
shows the options, `--run` writes them; options you added stay.

Every run prints the settings file and the ESP it installs to.
`/etc/pkgusr/kernel.local` (ESP only, read after `kernel.conf`) is written
when the system is built in a chroot beside another one. Booted by itself,
remove it; the run says so.

---

## Checking your version

The tools print a fingerprint of their own contents:

```sh
lfs --version              # name, version, build id
lfs-helper --version       # inside the chroot
```

Same build id means same code. The chroot copy refreshes automatically when you
enter it.

---

## Tests

```sh
make check                                 # all of it, as every release does (needs the books)
bash test_lfs_crosschain.sh ./lfs          # the same, by hand
bash test_lfs_crosschain.sh --list         # numbered blocks
bash test_lfs_crosschain.sh --from 300 --to 340 ./lfs
bash test_lfs_crosschain.sh --only firmware ./lfs
```

Each test encodes a bug that actually happened, with a comment explaining
what broke.

Run it as root. It runs isolated and cannot change the system:

- Every directory outside `/tmp` is a copy-on-write overlay; whatever the
  suite writes there is thrown away when it ends. `/` itself is read-only.
- No network, and a `/dev` without disks or consoles.
- `/sys` and `/proc/sys` are read-only.
- It sees only its own processes.

Without overlayfs the system is read-only instead, and checks that write it
fail. It needs `unshare` (util-linux) and namespace support in the kernel.

Run it from a directory holding all the tools — about 100 tests skip without
them. A selection re-executes a generated subset (preamble + chosen blocks +
summary); a block that needs something an earlier one computed says so
instead of passing quietly.

---

## Caveats

- **The kernel and the bootloader are separate, deliberate steps.**
  `build-all` builds neither; it ends by saying so. `lfs-kernel` builds the
  kernel from a config you edit first. Nothing is ever written to an ESP,
  boot sector or partition table unless you ask (`lfs config bootloader
  refind` adds an entry beside your existing one, on a mounted ESP).
- Built for SysV init. BLFS pages from the systemd book are used with a
  shim that turns `systemctl` calls into visible skips; `services.stack`
  installs the SysV boot scripts instead.
- Tested on x86_64 only.

---

## Licence

GPLv2-or-later.
