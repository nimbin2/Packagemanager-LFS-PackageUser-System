# /etc/pkgusr/skel-u_xdg/.bash_profile
# AI-modified: Claude Opus 5.5 (1.14.463)
#
# The login profile for SHARED package users -- the ones in the group on your
# XDG runtime directory.  It is what lets a program running as its own account
# reach your display, session bus and audio.
#
# Linked into a shared user's home by:
#     packagemanager user create <name> --access display,audio
#     packagemanager user setup  <name> --access display,audio
#
# XDG_RUNTIME_DIR below is written when the file is first installed, from the
# configured main user.  Edit it if your session lives somewhere else.

# The wrappers directory must be the first entry in the PATH.
# The /tools/bin directory must be the last entry in the PATH and can be
#   removed at the end of Chapter 6.
export PATH=/usr/lib/pkgusr:/bin:/usr/bin:/sbin:/usr/sbin:/tools/bin

# Make prompt reflect that we are a package user.
export PROMPT_COMMAND='PS1="package \u:"`pwd`"> "'

# THE SESSION THIS ACCOUNT MAY REACH (1.14.463).
#
# Its runtime directory is its OWN: the main user's is 0710 -- enter, not
# list, not write -- so a program that makes its own sockets and locks there
# (pipewire's client, dconf, at-spi) failed.  What it reaches of the main
# user's session are single sockets, by absolute path; whether it may
# connect is the socket's group (<prefix>share-display, -audio).  The
# launcher passes the current paths; these are the defaults for a plain
# `su - <account>`.
MAIN_RUNTIME=@XDG_RUNTIME_DIR@
export WAYLAND_DISPLAY="${WAYLAND_DISPLAY:-$MAIN_RUNTIME/wayland-1}"
# audio only where there is a server (AUDIO=alsa has none)
[ -z "${PIPEWIRE_REMOTE:-}" ] && [ -S "$MAIN_RUNTIME/pipewire-0" ] \
    && export PIPEWIRE_REMOTE="$MAIN_RUNTIME/pipewire-0"
[ -z "${PULSE_SERVER:-}" ] && [ -S "$MAIN_RUNTIME/pulse/native" ] \
    && export PULSE_SERVER="unix:$MAIN_RUNTIME/pulse/native"
#export DISPLAY=:0
XDG_RUNTIME_DIR="/tmp/runtime-$(id -un)"
mkdir -p -m 0700 "$XDG_RUNTIME_DIR" 2>/dev/null
# someone else's directory under that name is not ours to use
[ -O "$XDG_RUNTIME_DIR" ] || XDG_RUNTIME_DIR="$(mktemp -d /tmp/runtime-$(id -un).XXXXXX)"
export XDG_RUNTIME_DIR

# Go to the home directory whenever we su to a package user.
cd

if [ -d "$HOME/bin" ] ; then
  pathprepend $HOME/bin
fi
if [ -d "$HOME/.local/bin" ] ; then
  pathprepend $HOME/.local/bin
fi

for script in /etc/profile.d/*.sh ; do
    if [ -r $script ] ; then
        . $script
    fi
done
