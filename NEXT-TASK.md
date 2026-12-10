# First task for the next session

The steps for the machine are in **HANDOFF.md, "What to do next"** — one
list, kept there, so the two cannot drift apart (this file held a second
copy that stopped at 1.14.320).

## Still open in the tools, none blocking

  * tty1's second login prompt: `--noissue` is on all six agetty lines
    (12-09, HANDOFF 1.14.549).  Gone after the next reboot?
  * Before the reinstall, on the old system: `lfs-backup uncovered` (what
    the backup leaves behind), `lfs-backup list` (u_youtube, u_gemini,
    both vim schemes, the links ~/bin and ~/Git), then a fresh
    `lfs-backup create --run` (HANDOFF 1.14.555, 1.14.556).  The data
    partition (nvme0n1p8) must not be formatted.
  * syslog (1.14.560): after the tree's setup-system step 1 wrote it,
    `cp /mnt/lfs/etc/syslog.conf /etc/ && /etc/rc.d/init.d/sysklogd
    restart` on the old system; then /var/log/sys.log fills.
  * /etc/cron.daily/gitsync (the user's script) reads backup.conf itself
    and warns about the `~` line of [app:homes].
  * The tree restarts from snapshot at_llvm (chapters 5-6; 12-10).  Its
    /root was cleared: copy the backup archive in again before
    setup-system.  freetype2's check now rebuilds it in the stack itself.
  * After the reinstall: merge's `m` for fstab (the data partition, the
    bind), then a reboot -- ~/bin and ~/Git work once ~/Data is mounted.

## Run the test suite once, on the machine

    make check

In the sandbox it reads 907 PASS / 0 FAIL (1.14.563); 1.14.554 read the same without
overlayfs (LFS_TEST_NO_OVERLAY=1).  Run it as root: as a user it
stops at once.  It runs on an overlay copy of the system, in its own
namespaces, and cannot change the machine (HANDOFF 1.14.550).  The machine read 875 / 48
at 1.14.546: all 48 are fixed or explained in HANDOFF 1.14.547 (mostly the
machine leaking into the tests).  Run it again there.  A selection
(`--only N`, `--from N`) can cut a here-document and report failures a full
run does not: trust the full run.
