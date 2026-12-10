#!/bin/bash
# AI-modified: Claude Opus 5.5 (1.14.559)
# fcron-periodic.sh -- run-parts and the /etc/cron.* folders fcron's page sets
# up after the install.
#
# MISSED ONCE.  The BLFS fcron page installs /usr/bin/run-parts and the
# hourly/daily/weekly/monthly folders as root, in its configuration section,
# and the system table that calls them.  The table (systab.orig) arrived; the
# script it calls did not -- so every periodic job, make-ca's weekly
# certificate refresh among them, ran `run-parts` and found nothing.
#
# Everything here is checked first and only written when missing or wrong:
# an existing systab.orig is YOURS and is never overwritten.
#
# WRITTEN IS NOT LOADED (1.14.559).  The machine had systab.orig with the
# four run-parts lines since Nov 27 -- and no compiled table beside it, so
# fcron ran nothing, ever: /var/spool/fcron was p_blfs-bootscripts' (775),
# and /etc/fcron.conf p_fcron's, which fcron ignores ("must be owned by
# root:fcron").  A package-user install cannot give fcron the owners it
# checks; this step, as root, does -- and loads the table whenever fcron
# has none, not only the first time it is written.
set -u

fail=0
warn() { echo "!! $*"; fail=1; }
note() { echo "#  $*"; }

# R: a tree, for the suite (fcrontab itself always uses its built-in spool).
# The accounts are fcron's --with-username / --with-groupname.
R="${FCRON_ROOT:-}"
fu="${FCRON_USER:-fcron}"
fg="${FCRON_GROUP:-fcron}"
spool="$R/var/spool/fcron"

# ---- 0. the owners fcron checks before it reads anything ----------------
# fcron.conf, fcron.allow, fcron.deny: root:fcron, no more than 644 (fcron's
# Makefile installs them 640).  The spool: fcron:fcron 770.
if getent group "$fg" >/dev/null 2>&1 && getent passwd "$fu" >/dev/null 2>&1; then
    for f in fcron.conf fcron.allow fcron.deny; do
        p="$R/etc/$f"
        [ -f "$p" ] || continue
        m="$(stat -c %a "$p")"
        if [ "$(stat -c %U:%G "$p")" = "root:$fg" ] && [ $((8#$m & 8#7133)) = 0 ]; then
            continue
        fi
        _was="$(stat -c '%U:%G %a' "$p")"
        if chown "root:$fg" "$p" && chmod 640 "$p"; then
            note "$p: root:$fg 640 (was $_was -- fcron ignores it otherwise)"
        else
            warn "could not make $p root:$fg"
        fi
    done
    [ -d "$spool" ] || install -d "$spool" || warn "could not create $spool"
    if [ -d "$spool" ] && [ "$(stat -c '%U:%G %a' "$spool")" != "$fu:$fg 770" ]; then
        _was="$(stat -c '%U:%G %a' "$spool")"
        if chown "$fu:$fg" "$spool" && chmod 770 "$spool"; then
            note "$spool: $fu:$fg 770 (was $_was -- fcrontab could not write the compiled table)"
        else
            warn "could not make $spool $fu:$fg 770"
        fi
    fi
else
    warn "no '$fu' account or '$fg' group -- fcron's install makes them; build fcron first"
fi

# ---- 1. /usr/bin/run-parts, as the book writes it ------------------------
want="$(mktemp)"
cat > "$want" << "EOF"
#!/bin/sh
# run-parts:  Runs all the scripts found in a directory.
# from Slackware, by Patrick J. Volkerding with ideas borrowed
# from the Red Hat and Debian versions of this utility.

# keep going when something fails
set +e

if [ $# -lt 1 ]; then
  echo "Usage: run-parts <directory>"
  exit 1
fi

if [ ! -d $1 ]; then
  echo "Not a directory: $1"
  echo "Usage: run-parts <directory>"
  exit 1
fi

# There are several types of files that we would like to
# ignore automatically, as they are likely to be backups
# of other scripts:
IGNORE_SUFFIXES="~ ^ , .bak .new .rpmsave .rpmorig .rpmnew .swp"

# Main loop:
for SCRIPT in $1/* ; do
  # If this is not a regular file, skip it:
  if [ ! -f $SCRIPT ]; then
    continue
  fi
  # Determine if this file should be skipped by suffix:
  SKIP=false
  for SUFFIX in $IGNORE_SUFFIXES ; do
    if [ ! "$(basename $SCRIPT $SUFFIX)" = "$(basename $SCRIPT)" ]; then
      SKIP=true
      break
    fi
  done
  if [ "$SKIP" = "true" ]; then
    continue
  fi
  # If we've made it this far, then run the script if it's executable:
  if [ -x $SCRIPT ]; then
    $SCRIPT || echo "$SCRIPT failed."
  fi
done

exit 0
EOF
if [ -f "$R/usr/bin/run-parts" ] && cmp -s "$want" "$R/usr/bin/run-parts"; then
    note "/usr/bin/run-parts is there"
else
    [ -f "$R/usr/bin/run-parts" ] && note "/usr/bin/run-parts differs from the book's -- replacing it"
    if install -m 755 "$want" "$R/usr/bin/run-parts"; then
        note "installed /usr/bin/run-parts"
    else
        warn "could not install /usr/bin/run-parts"
    fi
fi
rm -f "$want"

# ---- 2. the folders the system table runs -------------------------------
for d in hourly daily weekly monthly; do
    if [ -d "$R/etc/cron.$d" ]; then
        continue
    fi
    install -v -d -m 754 "$R/etc/cron.$d" || warn "could not create /etc/cron.$d"
done

# ---- 3. the system table: only when there is none ----------------------
systab="$spool/systab.orig"
if [ -f "$systab" ]; then
    if grep -q "run-parts" "$systab" 2>/dev/null; then
        note "$systab calls run-parts"
    else
        note "$systab is yours and does not call run-parts; left as it is"
        note "  the book's lines, if you want them:  fcrontab -u systab -e"
    fi
else
    cat > "$systab" << "EOF"
&bootrun 01 * * * * root run-parts /etc/cron.hourly
&bootrun 02 4 * * * root run-parts /etc/cron.daily
&bootrun 22 4 * * 0 root run-parts /etc/cron.weekly
&bootrun 42 4 1 * * root run-parts /etc/cron.monthly
EOF
    note "wrote $systab (the book's four lines)"
fi

# ---- 4. ...and LOADED: fcron runs the compiled table, not the .orig ----
# fcrontab -z compiles systab.orig into new.systab; fcron takes it over as
# `systab` when signalled, or when it starts (the chroot has no daemon).
if [ -e "$spool/systab" ] || [ -e "$spool/new.systab" ]; then
    note "fcron has the system table"
elif ! command -v fcrontab >/dev/null 2>&1; then
    warn "no fcrontab -- build fcron first"
else
    _out="$(fcrontab -z -u systab 2>&1)"
    if [ -e "$spool/systab" ] || [ -e "$spool/new.systab" ]; then
        note "loaded the system table: fcrontab -z -u systab"
    else
        warn "fcrontab -z -u systab left no compiled table in $spool:"
        printf '%s\n' "$_out" | grep -iE "error|denied" | head -n3 | sed 's/^/     /'
    fi
fi

[ "$fail" = 0 ] || exit 1
exit 0
