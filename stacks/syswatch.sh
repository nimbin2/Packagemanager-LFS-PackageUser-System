#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.603)
# syswatch.sh -- the machine-state service: battery alerts and the critical
# poweroff, the battery and per-process CPU for the bar to show.
#
# "maybe its better we create something like a management service/program,
# so my bar dose not have to do that" -- swbr read the battery, decided when
# to warn, ran `poweroff` at 1 % (as the user: it needs root) and sampled
# every process for its workspace dots.  /usr/sbin/syswatch (systemtools) does
# that now, as root, from boot, bar or no bar; swbr shows what it writes.
#
# THIS WRITES, as root:
#   /etc/sysconfig/syswatch        the settings (only if there are none)
#   /etc/rc.d/init.d/syswatch      start | stop | reload | restart | status
#   rc*.d links                    only when the boot script is new: a
#                                  `packagemanager service syswatch disable`
#                                  of yours stays disabled
# and (re)starts it -- not in a chroot, where it would outlive the session.
# --check: the program, the settings, the boot script.
set -u

BIN="${SYSWATCH_BIN:-/usr/sbin/syswatch}"
CONF="${SYSWATCH_CONF:-/etc/sysconfig/syswatch}"
INIT="${SYSWATCH_INIT:-/etc/rc.d/init.d/syswatch}"
RCD="${SYSWATCH_RCD:-/etc/rc.d}"

if [ "${1:-}" = --check ]; then
    [ -x "$BIN" ] && [ -r "$CONF" ] && [ -x "$INIT" ]
    exit $?
fi

fail=0
warn() { echo "!! $*"; fail=1; }
note() { echo "#  $*"; }

[ -x "$BIN" ] || { warn "$BIN is missing -- it comes with systemtools: packagemanager stack base --only systemtools --run"; exit 1; }
command -v python3 >/dev/null 2>&1 || { warn "python3 is missing: syswatch is a python3 program"; exit 1; }

if [ ! -e "$CONF" ]; then
    mkdir -p "$(dirname "$CONF")"
    cat > "$CONF" << 'EOF'
# /etc/sysconfig/syswatch -- read by /usr/sbin/syswatch at start;
#   /etc/rc.d/init.d/syswatch reload  reads it again.
# Written once by lfs-pkgusr stacks/syswatch.sh; yours after that.

# BATTERY, read every BAT_INTERVAL seconds -> /run/syswatch/battery
BAT_INTERVAL=10
# a warning at each level, once on the way down (again after the charge came
# back above it, or the cable went in)
ALERT_LEVELS="30 20 10 5"
# the critical action, while discharging: hibernate | poweroff | suspend | none
# hibernate keeps the session and needs no power; it needs resume= on the
# kernel line (lfs-kernel enable hibernate) -- without it: poweroff.
# suspend keeps the session only while the last percent lasts.
# The countdown starts when the time left falls to CRITICAL_RESERVE +
# CRITICAL_GRACE seconds (at full load that is well above 1 %), or at
# CRITICAL %; it is the time left minus the reserve, 10 to CRITICAL_GRACE s.
CRITICAL=1
CRITICAL_ACTION=hibernate
CRITICAL_GRACE=60
# seconds hibernating itself needs (writing the RAM to swap): NVMe ~30,
# SATA SSD ~60
CRITICAL_RESERVE=45

# CPU per process, every CPU_INTERVAL seconds -> /run/syswatch/cpu  (0: off)
CPU_INTERVAL=3

# Warnings go to the desktop user's swbr: <runtime dir>/swbr.fifo.  Another
# FIFO here, or  MSG_FIFO=none  for the log only.
MSG_FIFO=
EOF
    note "wrote $CONF"
fi

new=no
[ -e "$INIT" ] || new=yes
mkdir -p "$(dirname "$INIT")"
cat > "$INIT" << 'EOF'
#!/bin/sh
########################################################################
# Begin syswatch
#
# Description : battery alerts, the critical poweroff, the machine's
#               state for the bar (/run/syswatch)
# Written by  : lfs-pkgusr stacks/syswatch.sh
########################################################################
### BEGIN INIT INFO
# Provides:            syswatch
# Required-Start:      $local_fs $syslog
# Should-Start:
# Required-Stop:       $local_fs
# Should-Stop:
# Default-Start:       2 3 4 5
# Default-Stop:        0 1 6
# Short-Description:   battery alerts and the machine's state
# Description:         Reads the battery and the CPU, warns through swbr,
#                      powers off at the critical level.
# X-LFS-Provided-By:   lfs-pkgusr
### END INIT INFO

. /lib/lsb/init-functions

BIN=/usr/sbin/syswatch
PIDFILE=/run/syswatch.pid

case "${1}" in
    start)
        log_info_msg "Starting syswatch..."
        start_daemon -p "$PIDFILE" "$BIN" --daemon
        evaluate_retval
        ;;
    stop)
        log_info_msg "Stopping syswatch..."
        killproc -p "$PIDFILE" "$BIN"
        evaluate_retval
        ;;
    reload)
        log_info_msg "Reloading syswatch..."
        killproc -p "$PIDFILE" "$BIN" -HUP
        evaluate_retval
        ;;
    restart)
        ${0} stop
        sleep 1
        ${0} start
        ;;
    status)
        statusproc -p "$PIDFILE" "$BIN"
        ;;
    *)
        echo "Usage: ${0} {start|stop|reload|restart|status}"
        exit 1
        ;;
esac

exit 0

# End syswatch
EOF
chmod 754 "$INIT"
note "wrote $INIT"

# AT BOOT -- once.  After syslog and the local file systems; stopped early
# on the way down.  Later runs leave the links as they are.
if [ "$new" = yes ]; then
    for r in 2 3 4 5; do
        mkdir -p "$RCD/rc$r.d"; ln -sf ../init.d/syswatch "$RCD/rc$r.d/S45syswatch"
    done
    for r in 0 1 6; do
        mkdir -p "$RCD/rc$r.d"; ln -sf ../init.d/syswatch "$RCD/rc$r.d/K20syswatch"
    done
    note "at boot: rc2-5.d/S45syswatch, rc0/1/6.d/K20syswatch"
fi

# NOW -- unless this is a chroot: a daemon started there outlives the
# session and keeps the tree busy
if [ "$(stat -c %d:%i / 2>/dev/null)" != "$(stat -c %d:%i /proc/1/root/. 2>/dev/null)" ]; then
    note "a chroot: syswatch starts at the next boot"
elif [ -n "${SYSWATCH_NO_START:-}" ]; then
    :
else
    "$INIT" restart >/dev/null 2>&1 && note "syswatch (re)started" || warn "$INIT restart failed -- $INIT start"
fi

echo
if [ "$fail" = 0 ]; then
    echo "# syswatch: battery alerts through swbr, $(. "$CONF"; echo "${CRITICAL_ACTION:-hibernate} at ${CRITICAL:-1} %");"
    echo "#   the state in /run/syswatch (battery, cpu) for the bar"
else
    echo "# fix the !! lines above"
fi
exit $fail
