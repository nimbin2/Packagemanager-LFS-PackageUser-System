#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.534)
#
# cfg modules-off -- kernel drivers that do not load at boot.
#
# "the kernel module should not be loaded by default.  we handle that with
# the bluetooth script."  udev loads a driver for every device it finds; a
# `blacklist` line in /etc/modprobe.d stops exactly that and nothing else --
# `modprobe btusb` (a bluetooth script, `webcam enable`) still loads it by
# name.  The list is /etc/sysconfig/modules-off, written once.
#
#   modules-off.sh            write the blacklist from the list
#   modules-off.sh --check    the blacklist names every module in the list
#
# What is loaded now stays loaded (a headset may be connected): it is gone
# from the next boot on, or now with  modprobe -r <module>.
CONF="${MODULES_OFF_CONF:-/etc/sysconfig/modules-off}"
OUT="${MODULES_OFF_OUT:-/etc/modprobe.d/modules-off.conf}"

if [ "${1:-}" = --check ]; then
    [ -f "$CONF" ] && [ -f "$OUT" ] || exit 1
    . "$CONF"
    for m in ${MODULES_OFF:-}; do
        grep -qx "blacklist $m" "$OUT" || exit 1
    done
    exit 0
fi

if [ ! -f "$CONF" ]; then
    mkdir -p "$(dirname "$CONF")"
    cat > "$CONF" <<'EOF'
# MODULES_OFF -- drivers udev must not load at boot (cfg modules-off).
# Load one by name when you want it:  modprobe <name>;  modprobe -r <name>.
#   btusb    bluetooth (the MediaTek MT7925 here, and most USB or built-in
#            bluetooth chips); a bluetooth script loads it when asked
# After a change:  packagemanager stack services --only modules-off --run
MODULES_OFF="btusb"
EOF
    echo "#  wrote $CONF"
fi
. "$CONF"

mkdir -p "$(dirname "$OUT")"
{
    echo "# written by lfs-pkgusr cfg modules-off from $CONF -- edit that file"
    for m in ${MODULES_OFF:-}; do echo "blacklist $m"; done
} > "$OUT.tmp" && mv "$OUT.tmp" "$OUT"
echo "#  wrote $OUT: ${MODULES_OFF:-(nothing)}"

builtin="/lib/modules/$(uname -r)/modules.builtin"
for m in ${MODULES_OFF:-}; do
    if [ -f "$builtin" ] && grep -q "/$m\.ko" "$builtin"; then
        echo "#  !! $m is BUILT INTO this kernel: a blacklist cannot stop it."
        echo "#     make it a module:  lfs-kernel config set <its symbol>=m"
    elif [ -d "/sys/module/$m" ]; then
        echo "#  $m is loaded now -- not from the next boot on (now: modprobe -r $m)"
    fi
done
echo
echo "# modules-off: ${MODULES_OFF:-nothing} stays unloaded at boot"
