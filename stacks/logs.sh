#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.613)
# logs.sh -- the system logs are root's to read.
#
# "i dont think thoose logs should be readable by anyone": syslogd makes the
# files /etc/syslog.conf names with the boot's umask, 0644 -- auth.log (every
# su and login), sys.log, kern.log, readable by every account, the
# application accounts included.  syslogd appends to a file that is there
# and keeps its mode, and nothing rotates these, so a mode set once stays.
#
# THIS WRITES, as root: each file syslog.conf names under /var/log -- made
# empty when it is not there yet, 0640 root:root when it is.
# --check: none of them can be read by other accounts.
set -u

CONF="${LOGS_SYSLOG_CONF:-/etc/syslog.conf}"
OWNER="${LOGS_OWNER:-root:root}"
MODE=0640

# the files syslog.conf writes: "-/var/log/x.log" or "/var/log/x.log",
# an option after ";" left off; "*" (every console) is not a file
log_files() {
    [ -r "$CONF" ] || return 0
    awk '!/^[[:space:]]*#/ && NF >= 2 {
            f = $NF; sub(/;.*/, "", f); sub(/^-/, "", f)
            if (f ~ /^\//) print f
         }' "$CONF" | sort -u
}

if [ "${1:-}" = --check ]; then
    while IFS= read -r f; do
        [ -e "$f" ] || continue
        [ -n "$(find "$f" -maxdepth 0 -perm /o=rwx 2>/dev/null)" ] && exit 1
    done < <(log_files)
    exit 0
fi

[ -r "$CONF" ] || { echo "#  no $CONF -- no syslog files to protect"; exit 0; }
fail=0
while IFS= read -r f; do
    if [ ! -e "$f" ]; then
        mkdir -p "$(dirname "$f")"
        ( umask 077; : > "$f" ) || { echo "!! could not make $f"; fail=1; continue; }
    fi
    chown "$OWNER" "$f" 2>/dev/null || { echo "!! could not chown $f"; fail=1; }
    chmod "$MODE" "$f" || { echo "!! could not chmod $f"; fail=1; continue; }
    echo "#  $f: $(stat -c '%a %U:%G' "$f")"
done < <(log_files)
exit "$fail"
