#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.539)
# signal-appimage.sh -- Signal Desktop for the account u_signal.
#
# "i somehow need a shared user for the signal web": Signal has no web
# version.  It ships one program for every distribution, an AppImage
# (signal.org/download/linux), signed with its own key, and it UPDATES
# ITSELF -- which matters: Signal Desktop stops working some weeks after a
# release.  So it lives where its account can replace it:
#
#   ~u_signal/signal/signal-desktop.AppImage     owned by u_signal
#
# THIS DOES, as root, once:
#   fetch the AppImage, its .gpg and Signal's key;
#   check the signature, and that the key is the one signal.org names
#     (fingerprint below) -- nothing is installed otherwise;
#   unpack it once in a scratch directory and ask ldd what the program is
#     missing here (an Electron app: gtk3, nss, alsa, cups ...), name it;
#   install it for the account.
# After that Signal's own updater keeps it current.  ALREADY THERE (a run
# that stopped at a missing library, 1.14.539): nothing is fetched again --
# only the library check runs, on the installed file.  To fetch it anew,
# remove ~u_signal/signal/signal-desktop.AppImage and run the step.
#
# NO FUSE 2 HERE (BLFS has fuse3; the AppImage wants libfuse.so.2), so the
# launcher runs it with APPIMAGE_EXTRACT_AND_RUN=1: the AppImage unpacks
# itself at each start and cleans up when Signal quits.
#
# --check: the AppImage is there, the account's, and runnable.
# SIGNAL_ACCOUNT, SIGNAL_HOME: override the account and its home (tests).
set -u

URL=https://updates.signal.org/desktop/signal-desktop.AppImage
SIG_URL=https://updates.signal.org/desktop/signal-desktop.AppImage.gpg
KEY_URL=https://updates.signal.org/static/desktop/appimage.asc
# signal.org/download/linux: "4B16B7232DFAA439AD791002EF9F501F13EED94C"
FPR=4B16B7232DFAA439AD791002EF9F501F13EED94C

say()  { printf '  %s\n' "$*"; }
fail() { printf '!! %s\n' "$*" >&2; exit 1; }

acct="${SIGNAL_ACCOUNT:-}"
if [ -z "$acct" ]; then
    _pre="${PKGUSR_SYS_USER_PREFIX:-}"
    [ -n "$_pre" ] || _pre="$(packagemanager config --show user-prefix 2>/dev/null | tr -d ' ')"
    acct="${_pre:-u_}signal"
fi
home="${SIGNAL_HOME:-$(getent passwd "$acct" | cut -d: -f6)}"
dest="$home/signal/signal-desktop.AppImage"

# signed by the key signal.org names: gpg's VALIDSIG line carries the
# signing key and, last, the primary key
valid_by() {   # <fingerprint> < gpg --status-fd output
    awk -v f="$1" '$2 == "VALIDSIG" && ($3 == f || $NF == f) { ok = 1 } END { exit !ok }'
}

if [ "${1:-}" = --check ]; then
    [ -n "$home" ] && [ -f "$dest" ] && [ -x "$dest" ] || exit 1
    [ -n "${SIGNAL_HOME:-}" ] || [ "$(stat -c %U "$dest" 2>/dev/null)" = "$acct" ] || exit 1
    exit 0
fi

[ "$(id -u)" = 0 ] || fail "run as root (it installs for $acct)"
[ -n "$home" ] && [ -d "$home" ] \
    || fail "no account $acct yet -- the line \`app signal\` above this step makes it"
tmp="$(mktemp -d /tmp/signal-appimage.XXXXXX)" || exit 1
trap 'rm -rf -- "$tmp"' EXIT

# what the program needs here: unpacked once, ldd on its ELF programs
libs_missing() {   # <AppImage> -- the libraries not found, space-separated
    cp "$1" "$tmp/check.AppImage" && chmod 755 "$tmp/check.AppImage" || return 2
    ( cd "$tmp" && ./check.AppImage --appimage-extract >/dev/null 2>&1 ) || return 2
    find "$tmp/squashfs-root" -maxdepth 1 -type f -perm -u+x \
         ! -name chrome-sandbox ! -name 'chrome_crashpad_handler' \
         -exec sh -c 'head -c4 "$1" | grep -q ELF && ldd "$1"' _ {} \; 2>/dev/null \
        | awk '/not found/ { print $1 }' | sort -u | tr '\n' ' '
    rm -rf "$tmp/squashfs-root" "$tmp/check.AppImage"
}

if [ -x "$dest" ]; then
    say "already installed: $dest  (Signal updates it itself)"
    missing="$(libs_missing "$dest")" || fail "the installed AppImage would not unpack"
else
    command -v gpg >/dev/null || fail "no gpg -- \`book gnupg2\` comes before this step"
    if command -v wget >/dev/null; then get() { wget -nv -O "$2" "$1"; }
    elif command -v curl >/dev/null; then get() { curl -fsSL -o "$2" "$1"; }
    else fail "neither wget nor curl"; fi

    say "fetching $URL"
    get "$URL" "$tmp/signal-desktop.AppImage" || fail "could not fetch $URL"
    get "$SIG_URL" "$tmp/signal-desktop.AppImage.gpg" || fail "could not fetch $SIG_URL"
    get "$KEY_URL" "$tmp/appimage.asc" || fail "could not fetch $KEY_URL"
    say "size: $(du -h "$tmp/signal-desktop.AppImage" | cut -f1)"

    mkdir -m 700 "$tmp/gnupg"
    gpg --homedir "$tmp/gnupg" --batch --quiet --import "$tmp/appimage.asc" 2>/dev/null \
        || fail "Signal's key would not import"
    gpg --homedir "$tmp/gnupg" --batch --status-fd 1 \
        --verify "$tmp/signal-desktop.AppImage.gpg" "$tmp/signal-desktop.AppImage" 2>/dev/null \
        | valid_by "$FPR" \
        || fail "the signature does not check out against $FPR -- nothing installed"
    say "signature: good, Signal's key $FPR"

    missing="$(libs_missing "$tmp/signal-desktop.AppImage")" \
        || fail "the AppImage would not unpack (--appimage-extract)"

    install -d -o "$acct" -g "$(id -gn "$acct")" -m 755 "$home/signal"
    install -o "$acct" -g "$(id -gn "$acct")" -m 755 "$tmp/signal-desktop.AppImage" "$dest"
    say "installed: $dest"
fi

# the book that has each, for the libraries an Electron program links
book_of() {
    case "$1" in
        libcups.so*)                                  echo cups ;;
        libnss3.so|libnssutil3.so|libsmime3.so)       echo nss ;;
        libnspr4.so|libplc4.so|libplds4.so)           echo nspr ;;
        libasound.so*)                                echo alsa-lib ;;
        libgtk-3.so*|libgdk-3.so*)                    echo gtk3 ;;
        libatk-1.0.so*|libatk-bridge-2.0.so*|libatspi.so*) echo at-spi2-core ;;
        libgbm.so*|libEGL.so*|libGL.so*)              echo mesa ;;
        libdrm.so*)                                   echo libdrm ;;
        libxkbcommon.so*)                             echo libxkbcommon ;;
        libdbus-1.so*)                                echo dbus ;;
        libX*|libxcb*)                                echo "xorg-libs (Xorg Libraries)" ;;
        *)                                            echo "?" ;;
    esac
}
if [ -n "$missing" ]; then
    printf '!! Signal will not start yet -- not on this machine:\n' >&2
    for l in $missing; do printf '     %-28s book: %s\n' "$l" "$(book_of "$l")" >&2; done
    printf '   Put those `book` lines above `cfg signal-appimage` in apps.stack, run it again\n' >&2
    printf '   (the AppImage stays; only this check runs again).\n' >&2
    exit 1
fi
say "start it with: signal   (unpacks itself at each start, a few seconds)"
exit 0
