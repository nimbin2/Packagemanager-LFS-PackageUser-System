#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.489)
# mountpoints.sh -- `cfg mountpoints`: every mount point /etc/fstab names
# exists, owned by whoever owns the home it sits in.
#
# THE BOOT SAID "S40mountfs ... exited with a return value of 1".  The
# fstab came back from the old system, and some of its mount points did
# not exist on the new one: `mount -a` fails on the first, and mountfs with
# it.  This step makes them:
#
#   * a mount point inside a user's home belongs to that user (its uid and
#     group), every directory it needs inside that home as well;
#   * anywhere else: root, 755;
#   * inside ANOTHER fstab mount that is not mounted right now: left alone --
#     made on the bare directory it would vanish under the mount.
#
# It also SAYS what mountfs and swap will still trip over, and touches none
# of it -- your fstab is yours:
#
#   * a device that is not here (UUID=, LABEL=, PARTUUID=, /dev/...): the
#     old system's disk?  `nofail` lets the boot go on without it;
#   * a type the running kernel does not know (not in /proc/filesystems,
#     no module);
#   * a swap entry without noauto that swapon -a cannot reach at S20 --
#     the file is on a filesystem mountfs mounts later (S40), or missing.
#     lfs's own swap file is `noauto`; init.d/swapfile (S41) switches it on.
#
#   bash mountpoints.sh           make the missing mount points, report the rest
#   bash mountpoints.sh --check   exit 1 while a mount point is missing
set -u
FSTAB="${MOUNTPOINTS_FSTAB:-/etc/fstab}"
PASSWD="${MOUNTPOINTS_PASSWD:-/etc/passwd}"
ROOT="${MOUNTPOINTS_ROOT:-}"            # tests: a tree instead of /
CHECK=0; [ "${1:-}" = --check ] && CHECK=1

say()  { printf '  %s\n' "$*"; }
note() { printf '  ! %s\n' "$*"; }

[ -r "$FSTAB" ] || { [ "$CHECK" = 1 ] && exit 0; say "no $FSTAB"; exit 0; }

# fstab's octal escapes: \040 is a space in a mount point
unesc() { printf '%b' "$(printf '%s' "$1" | sed 's/\\\([0-7][0-7][0-7]\)/\\0\1/g')"; }

# the mount points fstab names: "<device> <dir> <type> <options>"
ENTRIES=()
while read -r dev dir typ opts _rest; do
    case "$dev" in ''|\#*) continue ;; esac
    ENTRIES+=("$dev"$'\t'"$(unesc "$dir")"$'\t'"$typ"$'\t'"${opts:-defaults}")
done < "$FSTAB"

# virtual or not a directory: nothing to make
skip_dir() {
    case "$1" in
        none|swap|"") return 0 ;;
        /proc|/proc/*|/sys|/sys/*|/dev|/dev/*|/run|/run/*) return 0 ;;
        /*) return 1 ;;
    esac
    return 0
}

# the fstab mount point that is a proper ancestor of $1 (longest), or ""
fstab_parent() {
    local best="" e d
    for e in "${ENTRIES[@]}"; do
        d="$(printf '%s' "$e" | cut -f2)"
        skip_dir "$d" && continue
        [ "$d" = / ] && continue
        case "$1" in "$d"/*) [ "${#d}" -gt "${#best}" ] && best="$d" ;; esac
    done
    printf '%s' "$best"
}

# "uid:gid name home" of the user whose home holds $1 (longest home wins)
home_owner() {
    local best="" bo="" n x uid gid gecos home sh
    while IFS=: read -r n x uid gid gecos home sh; do
        case "$home" in ""|/) continue ;; esac
        home="${home%/}"
        case "$1" in
            "$home"/*) [ "${#home}" -gt "${#best}" ] && { best="$home"; bo="$uid:$gid $n"; } ;;
        esac
    done < "$PASSWD"
    [ -n "$best" ] && printf '%s %s' "$bo" "$best"
}

missing=()
for e in "${ENTRIES[@]}"; do
    d="$(printf '%s' "$e" | cut -f2)"
    skip_dir "$d" && continue
    [ -d "$ROOT$d" ] && continue
    p="$(fstab_parent "$d")"
    if [ -n "$p" ] && ! mountpoint -q "$ROOT$p" 2>/dev/null; then
        [ "$CHECK" = 1 ] || note "$d: inside $p, which is not mounted -- mount it, then: packagemanager stack services --only mountpoints --run"
        continue
    fi
    missing+=("$d")
done

if [ "$CHECK" = 1 ]; then
    [ "${#missing[@]}" = 0 ]
    exit $?
fi

echo "### mount points from $FSTAB"
for d in "${missing[@]}"; do
    ho="$(home_owner "$d")"
    own="0:0"; home=""; who=""
    [ -n "$ho" ] && read -r own who home <<< "$ho"
    # each missing directory on the way: the user's inside the home
    path=""
    IFS=/ read -r -a parts <<< "${d#/}"
    for part in "${parts[@]}"; do
        path="$path/$part"
        [ -d "$ROOT$path" ] && continue
        if ! mkdir -m 755 "$ROOT$path"; then
            note "$d: could not create $path"; continue 2
        fi
        case "$path" in
            "$home"/*) [ -n "$home" ] && chown "$own" "$ROOT$path" ;;
            *) chown 0:0 "$ROOT$path" ;;
        esac
    done
    if [ -n "$home" ]; then
        say "made $d  ($who's: it is in $home)"
    else
        say "made $d  (root, 755)"
    fi
done
[ "${#missing[@]}" = 0 ] && say "every mount point exists"

# ---- what mountfs and swap will still trip over -------------------------- #
have_dev() {
    case "$1" in
        UUID=*)     [ -e "$ROOT/dev/disk/by-uuid/${1#UUID=}" ] ;;
        LABEL=*)    [ -e "$ROOT/dev/disk/by-label/${1#LABEL=}" ] ;;
        PARTUUID=*) [ -e "$ROOT/dev/disk/by-partuuid/${1#PARTUUID=}" ] ;;
        PARTLABEL=*) [ -e "$ROOT/dev/disk/by-partlabel/${1#PARTLABEL=}" ] ;;
        /dev/*)     [ -e "$ROOT$1" ] ;;
        *)          return 0 ;;          # a file, a network share, a pseudo fs
    esac
}
# THIS SYSTEM'S SWAP FILE (1.14.489): the one lfs made and init.d/swapfile
# switches on at S41 -- with or without an fstab line.  "swap /swapfile: no
# such file" was the old system's line, while this one's file sat in
# /swap/swapfile; the report now names the line to write instead.
SWAPFILE=""
_sf="$ROOT/etc/rc.d/init.d/swapfile"
[ -r "$_sf" ] && SWAPFILE="$(sed -n 's/^F=//p' "$_sf" | head -n1)"
swap_hint() {   # swap_hint <the fstab's swap file>
    [ -n "$SWAPFILE" ] && [ "$SWAPFILE" != "$1" ] && [ -e "$ROOT$SWAPFILE" ] || return 0
    note "  this system's swap file is $SWAPFILE (init.d/swapfile switches it on after mountfs); the line is the old system's -- write instead:"
    note "    $SWAPFILE  none  swap  noauto  0 0"
}
fs_known() {
    case "$1" in auto|swap|none|bind|"") return 0 ;; esac
    grep -qw "$1" /proc/filesystems 2>/dev/null && return 0
    modprobe -n -q "$1" 2>/dev/null
}
for e in "${ENTRIES[@]}"; do
    IFS=$'\t' read -r dev d typ opts <<< "$e"
    case ",$opts," in *,noauto,*) auto=0 ;; *) auto=1 ;; esac
    case ",$opts," in *,nofail,*) nofail=1 ;; *) nofail=0 ;; esac
    if ! have_dev "$dev"; then
        if [ "$auto" = 1 ] && [ "$nofail" = 0 ]; then
            note "$d: $dev is not here -- mountfs fails on it.  The old system's disk?  Fix the line, or add nofail to its options."
        else
            say "$d: $dev is not here (noauto/nofail: the boot goes on)"
        fi
    fi
    if [ "$typ" != swap ] && ! fs_known "$typ"; then
        note "$d: the running kernel knows no '$typ' (no module either)"
    fi
    if [ "$typ" = swap ] && [ "$auto" = 1 ]; then
        case "$dev" in
            /*) if [ "${dev#/dev/}" = "$dev" ]; then          # a swap FILE
                    p="$(fstab_parent "$dev")"
                    if [ -n "$p" ]; then
                        note "swap $dev: on $p, which mountfs (S40) mounts after swap (S20) runs -- add noauto; init.d/swapfile (S41) can switch it on"
                        swap_hint "$dev"
                    elif [ ! -e "$ROOT$dev" ]; then
                        note "swap $dev: no such file -- swap fails at boot"
                        swap_hint "$dev"
                    fi
                fi ;;
        esac
    fi
done
exit 0
