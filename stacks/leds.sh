#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.517)
# leds.sh -- LEDs that stay off: at every boot, and after every resume.
#
# "turn of my thinkpad dot light on startup (save battery)": the red dot in
# a ThinkPad's lid logo is /sys/class/leds/tpacpi::lid_logo_dot, and `echo 0`
# into its brightness lasted until the next boot.
#
# THE LIST: /etc/sysconfig/leds, LEDS_OFF="tpacpi::lid_logo_dot" -- names
# from /sys/class/leds, separated by spaces.  Written once with that
# default, yours after that.  An LED this machine does not have is skipped.
#
# THIS WRITES, as root:
#   /etc/sysconfig/leds                  the list (only if there is none)
#   /etc/udev/rules.d/60-leds-off.rules  brightness 0 when the kernel adds
#                                        the LED -- every boot, no boot script
#   /usr/sbin/leds-off                   the same, now; the lid script runs
#                                        it after a resume, because the
#                                        firmware lights the dot again on wake
# --check: the list, the rule for every name on it, and leds-off are there.
# (Not the LEDs themselves: one you switch on by hand is your business.)
set -u

SYSCONF="${LEDS_SYSCONF:-/etc/sysconfig/leds}"
RULES="${LEDS_RULES:-/etc/udev/rules.d/60-leds-off.rules}"
BIN="${LEDS_BIN:-/usr/sbin/leds-off}"
SYSFS="${LEDS_SYSFS:-/sys/class/leds}"

LEDS_OFF=""
read_list() { LEDS_OFF=""; [ -r "$SYSCONF" ] && . "$SYSCONF"; }

if [ "${1:-}" = --check ]; then
    [ -r "$SYSCONF" ] && [ -x "$BIN" ] && [ -r "$RULES" ] || exit 1
    read_list
    for l in $LEDS_OFF; do
        grep -qF "KERNEL==\"$l\"" "$RULES" || exit 1
    done
    exit 0
fi

fail=0
warn() { echo "!! $*"; fail=1; }
note() { echo "#  $*"; }

if [ ! -e "$SYSCONF" ]; then
    mkdir -p "$(dirname "$SYSCONF")"
    cat > "$SYSCONF" << 'EOF'
# /etc/sysconfig/leds -- LEDs switched off at every boot and after a resume.
# Written by lfs-pkgusr stacks/leds.sh; edit freely, then run the step again:
#     packagemanager stack services --only leds --run
# Names from /sys/class/leds, separated by spaces; one this machine lacks is
# skipped.  tpacpi::lid_logo_dot is the red dot in a ThinkPad's lid logo.
LEDS_OFF="tpacpi::lid_logo_dot"
EOF
    note "wrote $SYSCONF: LEDS_OFF=\"tpacpi::lid_logo_dot\""
fi
read_list

# the program: now, and after every resume
mkdir -p "$(dirname "$BIN")"
cat > "$BIN" << 'EOF'
#!/bin/sh
# leds-off -- written by lfs-pkgusr stacks/leds.sh.
# Switches off the LEDs /etc/sysconfig/leds names (LEDS_OFF); an LED this
# machine does not have is skipped.  Run by the lid script after a resume.
CONF="${LEDS_SYSCONF:-/etc/sysconfig/leds}"
SYSFS="${LEDS_SYSFS:-/sys/class/leds}"
LEDS_OFF=""
[ -r "$CONF" ] && . "$CONF"
for l in $LEDS_OFF; do
    f="$SYSFS/$l/brightness"
    [ -w "$f" ] && echo 0 > "$f"
done
exit 0
EOF
chmod 755 "$BIN"

# the rule: one line per LED, whether it is here yet or not -- a module
# loaded later adds it, and the rule is waiting
mkdir -p "$(dirname "$RULES")"
{
    echo "# written by lfs-pkgusr stacks/leds.sh from $SYSCONF -- run the step again after editing it"
    for l in $LEDS_OFF; do
        echo "ACTION==\"add\", SUBSYSTEM==\"leds\", KERNEL==\"$l\", ATTR{brightness}=\"0\""
    done
} > "$RULES"
command -v udevadm >/dev/null 2>&1 && udevadm control --reload >/dev/null 2>&1

# and now
LEDS_SYSCONF="$SYSCONF" LEDS_SYSFS="$SYSFS" "$BIN"
if [ -z "$LEDS_OFF" ]; then
    note "LEDS_OFF is empty in $SYSCONF: nothing to switch off"
fi
for l in $LEDS_OFF; do
    f="$SYSFS/$l/brightness"
    if [ ! -e "$f" ]; then
        note "$l: not on this machine (yet) -- the rule waits for it"
    elif [ "$(cat "$f" 2>/dev/null)" = 0 ]; then
        note "$l: off"
    else
        warn "$l: still $(cat "$f" 2>/dev/null) -- echo 0 > $f"
    fi
done

echo
if [ "$fail" = 0 ]; then
    echo "# leds: off at every boot (udev) and after a resume (the lid script)"
else
    echo "# fix the !! lines above"
fi
exit $fail
