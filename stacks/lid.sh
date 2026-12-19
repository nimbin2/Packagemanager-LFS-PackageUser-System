#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.603)
# lid.sh -- closing the lid suspends the laptop; `lid off` keeps it awake.
#
# WHAT THE BOOK LEFT.  The acpid page's lid example runs
#     grep -q open /proc/acpi/button/lid/LID/state && exit 0
#     /usr/sbin/pm-suspend
# and pm-utils is not installed here: the lid closed, the panel went dark,
# and nothing suspended -- pm-suspend failed into acpid's log, unread.
#
# THIS WRITES, as root:
#   /etc/acpi/events/lid   every lid event, with acpid's event text (%e)
#   /etc/acpi/lid.sh       on "close": suspend, unless /run/lid/keep-awake
#                          exists; writes "mem" to /sys/power/state itself
#                          (s2idle or S3, whatever /sys/power/mem_sleep says)
# The switch is the `lid` command (systemtools).  /run is empty after a boot, so
# every boot starts with suspend-on-close; power-perms makes /run/lid
# writable for the power group, so `lid off` needs no root.
set -u

fail=0
warn() { echo "!! $*"; fail=1; }
note() { echo "#  $*"; }

command -v acpid >/dev/null 2>&1 || { warn "acpid is not installed: packagemanager stack services --run"; exit 1; }
install -d -m755 /etc/acpi/events || { warn "cannot create /etc/acpi/events"; exit 1; }

# `cat >` into an existing file keeps its owner (p_acpid wrote the book's).
cat > /etc/acpi/events/lid << 'EOF'
# written by lfs-pkgusr stacks/lid.sh -- every lid event, with its text:
# "button/lid LID close" / "button/lid LID open"
event=button/lid.*
action=/etc/acpi/lid.sh %e
EOF

cat > /etc/acpi/lid.sh << 'EOF'
#!/bin/sh
# written by lfs-pkgusr stacks/lid.sh -- run by acpid, as root.
# $1 button/lid  $2 LID  $3 close|open
# Lid closed: suspend, unless `lid off` left /run/lid/keep-awake.
KEEP=/run/lid/keep-awake

case "${3:-}" in
    open)  exit 0 ;;
    close) ;;
    *)     # no event text (run by hand): ask the lid itself
           for s in /proc/acpi/button/lid/*/state; do
               grep -q open "$s" 2>/dev/null && exit 0
           done ;;
esac

if [ -e "$KEEP" ]; then
    logger -t lid "lid closed: kept awake ($KEEP)"
    exit 0
fi

# one suspend at a time: a bouncing lid sends several events
mkdir -p /run/lid
exec 9> /run/lid/lock
flock -n 9 || exit 0

logger -t lid "lid closed: suspending ($(cat /sys/power/mem_sleep 2>/dev/null))"
sync
echo mem > /sys/power/state || logger -t lid "suspend failed"
logger -t lid "resumed"
# the firmware lights LEDs again on wake (a ThinkPad's lid-logo dot):
# whatever /etc/sysconfig/leds switches off, off again (stacks/leds.sh)
[ -x /usr/sbin/leds-off ] && /usr/sbin/leds-off
EOF
chmod 755 /etc/acpi/lid.sh
note "wrote /etc/acpi/events/lid and /etc/acpi/lid.sh"

# ONE PLACE DECIDES (1.14.572).  elogind -- installed for the desktop, and
# started by D-Bus whenever something asks for it -- acts on the lid and on
# the power, suspend and hibernate keys by itself (logind's defaults:
# suspend, poweroff, ...).  Beside acpid that is a second suspend on every
# close: the laptop went to sleep again right after it was opened.  acpid
# decides; elogind leaves all of them alone.  The power button does nothing
# (there is no acpid rule for it): sleep is `zzz`, off is `poweroff`.
install -d -m755 /etc/elogind/logind.conf.d || warn "cannot create /etc/elogind/logind.conf.d"
cat > /etc/elogind/logind.conf.d/50-lfs-pkgusr.conf << 'EOF'
# written by lfs-pkgusr stacks/lid.sh -- acpid handles the lid
# (/etc/acpi/lid.sh); the keys are left alone: `zzz`, `poweroff`.
[Login]
HandlePowerKey=ignore
HandlePowerKeyLongPress=ignore
HandleRebootKey=ignore
HandleSuspendKey=ignore
HandleHibernateKey=ignore
HandleLidSwitch=ignore
HandleLidSwitchExternalPower=ignore
HandleLidSwitchDocked=ignore
EOF
note "wrote /etc/elogind/logind.conf.d/50-lfs-pkgusr.conf (elogind ignores the lid and the keys)"
pgrep -x elogind >/dev/null 2>&1 \
    && note "elogind is running: it reads that at its next start (a reboot)"

# acpid reads its rules at start; HUP makes it read them again
if pgrep -x acpid >/dev/null 2>&1; then
    pkill -HUP -x acpid && note "acpid reloaded"
else
    note "acpid is not running: /etc/rc.d/init.d/acpid start"
fi

# the kernel side: no lid events without the ACPI button driver
[ -d /proc/acpi/button/lid ] || [ -d /sys/bus/acpi/drivers/button ] \
    || note "no ACPI button driver in this kernel: ACPI_BUTTON=y (lfs-kernel enable amd-laptop)"
grep -q mem /sys/power/state 2>/dev/null \
    || note "this kernel cannot suspend to RAM: SUSPEND=y (lfs-kernel enable amd-laptop)"

# /run/lid for the power group: power-perms makes it at every boot
if grep -q '/run/lid' /etc/rc.d/init.d/power-perms 2>/dev/null; then
    /etc/rc.d/init.d/power-perms start >/dev/null 2>&1
else
    warn "power-perms does not make /run/lid yet: packagemanager stack services --only power --run"
fi

echo
if [ "$fail" = 0 ]; then
    echo "# lid: close = suspend; \`lid off\` keeps working with the lid closed"
    echo "#   test it now:  close the lid, open it, then  grep lid: /var/log/sys.log"
else
    echo "# fix the !! lines above"
fi
exit $fail
