#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.629)
# systemtools.sh -- install the system tools under ONE package user.
#
# The work is in stacks/systemtools/install_systemtools, an ordinary package-
# user script: p_<desktop user> owns the files, pkg.lst records them, `verify`
# lists it, and `packagemanager remove <desktop user>` takes it all away again.  This step
# only does the two things a package user may not do itself: create the
# account, and set the setuid bit on the seatd wrapper.
set -u

here="$(cd "$(dirname "$0")" && pwd)"
script="$here/systemtools/install_systemtools"
[ -f "$script" ] || { echo "!! missing $script"; exit 1; }

u="${LFS_DESKTOP_USER:-}"
[ -z "$u" ] && [ -r /etc/pkgusr/desktop-user ] && u="$(head -n1 /etc/pkgusr/desktop-user)"
if [ -z "$u" ] || ! id "$u" >/dev/null 2>&1; then
    echo "!! no desktop user.  seatd-user is compiled for ONE username."
    echo "     useradd -m -G users <name> && passwd <name>"
    echo "     (the sway stack's sway-session step adds video and audio)"
    echo "     LFS_DESKTOP_USER=<name> packagemanager stack base --only systemtools --run"
    exit 1
fi
printf '%s\n' "$u" > /etc/pkgusr/desktop-user
echo "# desktop user: $u"

# 1. the account, named after the person: p_<user>.  Their software, their
#    name -- `verify`, pkg.lst and `packagemanager remove` all say it.
pkg="${SYSTEMTOOLS_NAME:-$u}"
acct="p_$pkg"
if ! id "$acct" >/dev/null 2>&1; then
    packagemanager add-user "$pkg" || {
        echo "!! could not create the package user '$pkg'"; exit 1; }
fi

# 2. CLEAR THE WAY FOR THE WRAPPER.
#
# /usr/bin is sticky (drwxrwxr-t), so only a file's owner may replace it --
# and once step 3 below has made seatd-<user> root-owned and setuid, the
# package user can no longer overwrite it:
#     install: cannot remove '/usr/bin/seatd-n76310': Operation not permitted
# Root can, and root is running this.  Move it aside before the build so
# the package user writes a fresh one, and step 6 puts the bit back.
#
# KEPT UNTIL THE NEW ONE IS IN (1.14.620).  "we miss the seatd daemon now
# somehow ... i cannot start the wayland session": a changed tool in
# stacks/systemtools/ runs this step again, the old wrapper was REMOVED
# here, the build after it failed -- and sway had no seat.  Now a failed
# build puts the old one back.
#
# THE SETUID PROGRAMS, ONE LIST (1.14.629): the seat wrapper and
# user-service, each moved aside, put back, and given its bit alike.
SUID_FILES=("/usr/bin/seatd-$u" /usr/bin/user-service)
for w in "${SUID_FILES[@]}"; do
    if [ -e "$w" ] && [ "$(stat -c %U "$w")" != "$acct" ]; then
        mv -f "$w" "$w.prev" && echo "# moved the old $w aside (root-owned; the build replaces it)"
    fi
done
keep_old() {   # no new one: the old one back, as it was
    local w
    for w in "${SUID_FILES[@]}"; do
        [ ! -e "$w" ] && [ -e "$w.prev" ] && mv -f "$w.prev" "$w" \
            && echo "!! the previous $w is back"
    done
    return 0
}

# 3. THE HOME MUST BE WHERE EVERY TOOL LOOKS.
#
# add_package_user (the hint's helper) puts a new account's home at
# /usr/src/<acct>, without the pkgusr/ component, and pm-install then works
# there while `verify` scans /usr/src/pkgusr -- so the package installs and
# is reported "not installed", with its pkg.lst in a directory nothing reads.
# fix-home is the repair; run it before anything else touches the account.
lfs-helper fix-home "$acct" --run >/dev/null 2>&1 || true
canon="/usr/src/pkgusr/$acct"
real="$(getent passwd "$acct" | cut -d: -f6)"
if [ "$real" != "$canon" ]; then
    echo "!! $acct's home is $real, but every tool looks in $canon."
    echo "   Repair it, then re-run this step:"
    echo "     lfs-helper fix-home $acct --run"
    exit 1
fi

# 4. REFRESH THE HOME COPY.
#
# pm-install prefers the script already in the package home (1.14.21): an
# edit there survives, which is right for a book page someone tweaked.  But
# THIS script is shipped and updated by releases, and the home copy is a
# stale duplicate -- the run kept using an old one and the fixes never took
# effect.  Root owns this decision: copy when they differ.
home_script="$(getent passwd "$acct" | cut -d: -f6)/$(basename "$script")"
if [ -f "$home_script" ] && ! cmp -s "$script" "$home_script"; then
    install -m 755 -o "$acct" -g "$acct" "$script" "$home_script" \
        && echo "# refreshed $home_script from the shipped copy"
fi

# 5. build and install as that user, through the one runner
DESKTOP_USER="$u" SYSTEMTOOLS_NAME="$pkg" lfs-helper pm-install "$acct" "$script" \
    || { keep_old; exit 1; }

# 6. the setuid bit: root's job, refused to the package user on purpose.
#    4750 root:<user>: the desktop user alone runs them.
for w in "${SUID_FILES[@]}"; do
    if [ -f "$w" ]; then
        chown root:"$u" "$w" && chmod 4750 "$w" \
            && echo "# $w  -> $(stat -c '%a %U:%G' "$w")"
        rm -f "$w.prev"
    else
        echo "!! $w was not installed -- see the build output above"
        keep_old
        exit 1
    fi
done
# 6a. what user-service may run: root's list, written from the shipped one
#     on every run (yours: /etc/pkgusr/user-service.local, also root's)
#     -- plus `owner <the package user>`: the scripts are its files, and
#     user-service runs no other account's but root's.  The desktop-user
#     file is what user-service checks the caller against: root's alone.
_usc="$(dirname "$script")/user-service.conf"
if [ -f "$_usc" ]; then
    _ust="$(mktemp)" && { cat "$_usc"; printf '\n# the scripts are this package user'"'"'s (the systemtools step)\nowner %s\n' "$acct"; } > "$_ust" \
        && install -o root -g root -m 644 "$_ust" /etc/pkgusr/user-service.conf \
        && echo "# /etc/pkgusr/user-service.conf: $(grep -cE '^[a-z]' "$_usc") action(s), scripts of $acct -- user-service lists them"
    rm -f "$_ust"
    chown root:root /etc/pkgusr/desktop-user && chmod 644 /etc/pkgusr/desktop-user
fi

# 6b. cursor: a setting that exists is handed to the desktop user -- no
#     root's password for `cursor <size>` from now on (1.14.595)
if [ -x /usr/bin/cursor ] && [ -r /etc/sysconfig/cursor ]; then
    /usr/bin/cursor --setup | sed 's/^/# /'
fi

# 7. `sway` should start the wrapper
home="$(getent passwd "$u" | cut -d: -f6)"
if ! grep -qs "alias sway=" "$home/.bashrc" 2>/dev/null; then
    printf "\n# start sway through the wrapper\nalias sway='sway_start'\n" >> "$home/.bashrc"
    chown "$u:$u" "$home/.bashrc"
    echo "# added  alias sway='sway_start'  to $home/.bashrc"
fi
# 8. the manifest must exist where verify reads it, or the package is
#    installed and invisible
if [ ! -s "$canon/pkg.lst" ]; then
    echo "!! $canon/pkg.lst is missing or empty -- the files were installed"
    echo "   but nothing records them, so verify will say 'not installed'."
    echo "     packagemanager reload-pkg-list $pkg"
    exit 1
fi
echo "# $(grep -c . "$canon/pkg.lst") file(s) recorded in $canon/pkg.lst"
echo "# done -- everything of yours is owned by $acct:"
echo "#     packagemanager verify | grep $pkg"
echo "#     cat /usr/src/pkgusr/$acct/pkg.lst"
