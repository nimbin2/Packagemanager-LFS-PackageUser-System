#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.610)
# sway-session.sh -- wire the session together (root step, idempotent).
set -u
# The desktop user: LFS_DESKTOP_USER, or what systemtools.sh recorded in
# /etc/pkgusr/desktop-user -- one answer for both scripts.  (LFS_HOME_USER
# is still honoured for old invocations.)  Unknown = skip the config
# skeleton below, nothing else here needs it.
HOME_USER="${LFS_DESKTOP_USER:-${LFS_HOME_USER:-}}"
[ -z "$HOME_USER" ] && [ -r /etc/pkgusr/desktop-user ] \
    && HOME_USER="$(head -n1 /etc/pkgusr/desktop-user)"
[ -n "$HOME_USER" ] && printf '%s\n' "$HOME_USER" > /etc/pkgusr/desktop-user
HOME_DIR="/home/${HOME_USER:-nobody-set}"

# 1. one launcher: the checks sway needs, then sway.
#
# The seat comes from seatd, not elogind: elogind only registers a session
# through pam_elogind, and Linux-PAM is not on this system, so a tty login
# has no logind session for libseat to find.  Saying the backend explicitly
# means libseat does not try logind first and fail with a puzzling message.
cat > /usr/bin/sway-session <<'LAUNCH'
#!/bin/bash
# start sway from a plain tty login.  The session bus and XDG_RUNTIME_DIR
# are NOT set up here -- that is yours to arrange.
export XDG_CURRENT_DESKTOP=sway
export LIBSEAT_BACKEND=seatd

# The seat comes from seatd-user: a setuid wrapper compiled for one username,
# installed as /usr/bin/seatd-<user> by the systemtools step.  No daemon runs at
# boot and there is no `seat` group, so check for the wrapper instead.
# (It said /bin here while systemtools installs to /usr/bin -- on a system where
#  /bin is a symlink to /usr/bin that works by accident, and on one where it
#  is not it reports a missing file that exists.)
if ! command -v "seatd-$(id -un)" >/dev/null 2>&1; then
    echo "sway-session: seatd-$(id -un) is not on PATH -- nothing will give" >&2
    echo "  sway a seat.  As root:  packagemanager stack base --run --only systemtools" >&2
    echo "  (or use your own launcher: sway_start)" >&2
    exit 1
fi
# INPUT DEVICES COME FROM UDEV, NOT FROM /dev.
#
# libinput enumerates through libudev, which reads /run/udev -- so in a
# chroot without the host's /run bind-mounted there are no input devices at
# all, and the failure names libinput rather than the chroot:
#     libinput initialization failed, no input devices
#     Failed to start backend
# The compositor is fine; it has nothing to listen to.
if [ ! -d /run/udev ]; then
    echo "sway-session: /run/udev is missing, so libinput will find no input" >&2
    echo "  devices and the backend will fail.  Two causes:" >&2
    echo "    * a chroot -- udev's database lives in the host's /run." >&2
    echo "      Boot the system, or bind-mount /run and /dev into the chroot." >&2
    echo "    * udev is not running -- check /etc/rc.d/init.d/udev status" >&2
    echo "  To prove the REST works anyway, with no keyboard or mouse:" >&2
    echo "    WLR_LIBINPUT_NO_DEVICES=1 sway_start" >&2
    exit 1
fi
# ...and a compositor needs the VT it was started from.  Started from a
# different tty than the one seatd bound, it opens nothing.
if [ -n "${XDG_VTNR:-}" ] && [ -r /sys/class/tty/tty0/active ]; then
    _active="$(cat /sys/class/tty/tty0/active 2>/dev/null)"
    if [ -n "$_active" ] && [ "$_active" != "tty$XDG_VTNR" ]; then
        echo "sway-session: you are on tty$XDG_VTNR but $_active is the active" >&2
        echo "  console.  Switch to it and start sway there." >&2
        exit 1
    fi
fi

# THE SESSION BUS AND XDG_RUNTIME_DIR ARE DELIBERATELY NOT HANDLED HERE.
# They are yours; this launcher only checks the seat, udev and the VT, and
# then starts the compositor with whatever environment you gave it.
exec sway "$@"
LAUNCH
chmod 755 /usr/bin/sway-session

# 2. AUDIO: which sound server, if any -- /etc/sysconfig/audio.
#
#   AUDIO=alsa      no server (the default).  Apps open ALSA themselves.
#   AUDIO=pipewire  pipewire + wireplumber, started with the session
#   AUDIO=pulse     a PulseAudio server: pipewire-pulse on pipewire, or
#                   pulseaudio's own daemon where pipewire is not installed
#
# The packages stay installed either way: apps LINK libpulse and
# libpipewire, and the choice is only what RUNS.  Nothing starts at boot;
# `exec audio-start` in the sway config starts what AUDIO says.  Set it
# with AUDIO=<choice> on this step, or edit the file.
want="${AUDIO:-}"
case "$want" in alsa|pipewire|pulse|"") ;; *)
    echo "!! AUDIO=$want -- alsa, pipewire or pulse"; exit 1 ;;
esac
if [ -n "$want" ] || [ ! -f /etc/sysconfig/audio ]; then
    mkdir -p /etc/sysconfig
    cat > /etc/sysconfig/audio <<SYSCONF
# /etc/sysconfig/audio -- the sound server of the desktop session.
# Written by the sway-session step (lfs-pkgusr); edit freely.
#   alsa      no server: apps use ALSA directly.  Apps that only speak
#             PulseAudio (Firefox, many Electron apps) stay silent until
#             you run:  audio-start pulse
#   pipewire  pipewire + wireplumber
#   pulse     a PulseAudio server (pipewire-pulse, else pulseaudio)
# Read by audio-start (in the sway config: exec audio-start).
AUDIO=${want:-alsa}
SYSCONF
    echo "# wrote /etc/sysconfig/audio: AUDIO=${want:-alsa}"
fi
. /etc/sysconfig/audio

# NOTHING STARTS BEHIND YOUR BACK.  libpulse autospawns a pulseaudio
# daemon whenever an app wants one -- a server running while AUDIO says
# alsa, or a second one beside pipewire-pulse.  audio-start starts
# servers; clients never do.
if [ -f /etc/pulse/client.conf ]; then
    if grep -qE '^[[:space:]]*autospawn[[:space:]]*=[[:space:]]*no' /etc/pulse/client.conf; then
        :
    elif grep -qE '^[[:space:]]*[;#]?[[:space:]]*autospawn[[:space:]]*=' /etc/pulse/client.conf; then
        sed -i -E 's/^[[:space:]]*[;#]?[[:space:]]*autospawn[[:space:]]*=.*/autospawn = no/' /etc/pulse/client.conf
        echo "# /etc/pulse/client.conf: autospawn = no"
    else
        echo "autospawn = no" >> /etc/pulse/client.conf
        echo "# /etc/pulse/client.conf: autospawn = no"
    fi
fi

# ALSA's DEFAULT DEVICE.  pipewire can route ALSA's "default" into itself
# (alsa conf.d 99-pipewire-default.conf); with no pipewire running, every
# plain ALSA app then has no sound.  Only with AUDIO=pipewire|pulse.
f=/etc/alsa/conf.d/99-pipewire-default.conf
if [ "$AUDIO" = alsa ] && [ -e "$f" ]; then
    mv -f "$f" "$f.off" && echo "# AUDIO=alsa: $f -> .off (ALSA's default stays the card)"
elif [ "$AUDIO" != alsa ] && [ -e "$f.off" ] && [ ! -e "$f" ]; then
    mv -f "$f.off" "$f" && echo "# AUDIO=$AUDIO: $f back on"
fi

cat > /usr/bin/audio-start <<'AS'
#!/bin/bash
# audio-start -- start this session's sound server, as AUDIO says.
#   audio-start                       what /etc/sysconfig/audio says
#   audio-start alsa|pipewire|pulse   that, this once
#   audio-start stop                  stop your sound servers
#   audio-start status
# Written by the sway-session step (lfs-pkgusr).
[ -r /etc/sysconfig/audio ] && . /etc/sysconfig/audio
mode="${1:-${AUDIO:-alsa}}"
up()  { pgrep -u "$(id -u)" -x "$1" >/dev/null; }
run() { command -v "$1" >/dev/null || { echo "!! $1 is not installed"; return 1; }
        up "$1" || { setsid "$@" >/dev/null 2>&1 < /dev/null & }; }
case "$mode" in
    alsa)     echo "# AUDIO=alsa: no sound server (apps use ALSA directly)" ;;
    pipewire) run pipewire && run wireplumber && echo "# pipewire is up" ;;
    pulse)    if command -v pipewire >/dev/null; then
                  run pipewire && run wireplumber && run pipewire-pulse \
                      && echo "# PulseAudio server: pipewire-pulse"
              else
                  pulseaudio --start && echo "# PulseAudio server: pulseaudio"
              fi ;;
    stop)     for p in pipewire-pulse wireplumber pipewire; do pkill -u "$(id -u)" -x "$p"; done
              pulseaudio --kill 2>/dev/null
              echo "# sound servers stopped" ;;
    status)   echo "AUDIO=${AUDIO:-alsa}  (/etc/sysconfig/audio)"
              for p in pipewire wireplumber pipewire-pulse pulseaudio; do
                  up "$p" && echo "  running: $p"
              done; true ;;
    *)        echo "Usage: audio-start [alsa|pipewire|pulse|stop|status]"; exit 1 ;;
esac
rc=$?
# the new sockets get their group (the accounts with audio access), the
# same way the session's own start did it
case "$mode" in pipewire|pulse)
    command -v xdg-runtime-share >/dev/null \
        && { setsid xdg-runtime-share 15 >/dev/null 2>&1 < /dev/null & } ;;
esac
exit $rc
AS
chmod 755 /usr/bin/audio-start
# the old name, for sway configs that still say it
printf '#!/bin/sh\nexec audio-start pipewire\n' > /usr/bin/pipewire-start
chmod 755 /usr/bin/pipewire-start
echo "# audio: AUDIO=$AUDIO -- in the sway config:  exec audio-start"

# 3. a sway config skeleton for the desktop user, only if none exists
if [ -d "$HOME_DIR" ] && [ ! -f "$HOME_DIR/.config/sway/config" ]; then
    mkdir -p "$HOME_DIR/.config/sway"
    cp /etc/sway/config "$HOME_DIR/.config/sway/config" 2>/dev/null || true
    {
        echo ""
        echo "# --- added by the sway stack ---"
        echo "exec swbr"
        echo "exec audio-start   # the sound server AUDIO names (/etc/sysconfig/audio)"
        echo 'bindsym Mod4+b exec browser-mini'
        echo 'bindsym Mod4+a exec swas'
        echo 'bindsym Mod4+Tab exec swov'
    } >> "$HOME_DIR/.config/sway/config"
    chown -R "$HOME_USER:" "$HOME_DIR/.config/sway" 2>/dev/null || true
    echo "# wrote $HOME_DIR/.config/sway/config"
fi
[ -n "$HOME_USER" ] || echo "# no desktop user known (LFS_DESKTOP_USER unset, no /etc/pkgusr/desktop-user): sway config skeleton skipped"

# 4. THE DESKTOP USER'S DEVICE GROUPS (1.14.513).
#
# init-accounts makes the login account with `users` only, and nothing gave
# it more: the keyboard backlight said no to its own user.  light's
# 90-backlight.rules hands /sys/class/backlight/*/brightness and
# /sys/class/leds/*/brightness to `video`; /dev/video* (cameras) are
# video's too, and /dev/snd/* audio's.  The seat is seatd's, not a logind
# session's, so no uaccess ACL opens those devices -- the groups do.
#   DESKTOP_GROUPS="video audio"   (the default; on this step's line, or
#                                   in the environment)
# Added, never removed: taking someone out of a group is a decision.
DESKTOP_GROUPS="${DESKTOP_GROUPS:-video audio}"
desktop_groups() {   # desktop_groups <user> <group>...
    local u="$1" g added="" have="" fail=0; shift
    for g in "$@"; do
        if ! getent group "$g" >/dev/null 2>&1; then
            echo "#  no group $g on this system -- skipped"
            continue
        fi
        have="$have $g"
        id -nG "$u" 2>/dev/null | tr ' ' '\n' | grep -qx "$g" && continue
        usermod -aG "$g" "$u" 2>/dev/null
        # usermod has returned 0 and changed nothing before: read it back
        if id -nG "$u" 2>/dev/null | tr ' ' '\n' | grep -qx "$g"; then
            added="$added $g"
        else
            echo "!! $u is still not in $g:  usermod -aG $g $u"
            fail=1
        fi
    done
    if [ -n "$added" ]; then
        echo "# $u joined:$added -- log out and in again for it to count"
    elif [ -n "$have" ]; then
        echo "# $u is in:$have"
    fi
    return "$fail"
}
if [ -n "$HOME_USER" ] && id "$HOME_USER" >/dev/null 2>&1; then
    # shellcheck disable=SC2086 # a list of names, split on purpose
    desktop_groups "$HOME_USER" $DESKTOP_GROUPS || exit 1
else
    echo "# no desktop user known: device groups ($DESKTOP_GROUPS) not given to anyone"
fi
echo "# session wired: log in on a tty and run: sway  (alias for sway_start)"
