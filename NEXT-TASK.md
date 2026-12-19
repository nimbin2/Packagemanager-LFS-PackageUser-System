# First task for the next session

The steps for the machine are in **HANDOFF.md, "What to do next"** — one
list, kept there, so the two cannot drift apart (this file held a second
copy that stopped at 1.14.320).

## Still open in the tools, none blocking

  * tty1's second login prompt: `--noissue` is on all six agetty lines
    (12-09, HANDOFF 1.14.549).  Gone after the next reboot?
  * The data partition (nvme0n1p8) must not be formatted by any install.
  * The full run finished 12-16 (8h 54m, exit 0).  Before its first boot:
    sway-session put back, /etc/profile reads profile.d (done 12-16);
    /etc/bashrc: the .new taken, then `stack system --only app-users
    --run` for its SHARED_ line; boot-entry --run (resume= in NimGnu_dev);
    a snapshot.
  * Hibernation on the host (12-16): zzz test passes; a real hibernate
    woke with a picture, but Wi-Fi did not restore (1.14.597: syswatch sets
    it up again).  If the black screen comes back: sys.log after a minute,
    then a nomodeset wake.
  * First boot 12-16: root had no password (`x`, fixed in 1.14.592 --
    set it in the chroot: passwd root); wpa_supplicant FAILed (network
    came back after the wifi check -- rerun `--only net-wifi`); the udev
    mic rule with uid 30000 is the user's own.
  * After the new system's first boot: `lfs-backup merged` -- what the
    backup took over the fresh files (yours kept beside), fstab merged,
    what stays .new (the account databases).  ~/bin and ~/Git work once
    ~/Data is mounted.
  * `mirror` (1.14.588, mytools) wants a try on the real screens.
  * `cursor 48` once in a terminal (1.14.589: system-wide, root's password),
    then log in again; the app accounts' launchers want regenerating
    (`packagemanager stack system --only app-users --run`) to stop passing
    the session's old size.
  * Hibernation on the host: `lfs-kernel boot-entry` shows which kernel
    boots and whether its config has HIBERNATION; --run sets resume= in
    refind.conf's NimGnu entries.  The new system: `lfs-kernel enable
    hibernate` before its kernel build if kernel.conf lacks it.

  Done by the user (12-15): syslog on the old system, the gitsync `~`
  warning, uid/gid 1000 on the host, mpv-extended builds; the snapshot
  restart is moot (a fresh run since).

## Run the test suite once, on the machine

    make check

In the sandbox it reads 943 PASS / 0 FAIL (1.14.597); 1.14.554 read the same without
overlayfs (LFS_TEST_NO_OVERLAY=1).  Run it as root: as a user it
stops at once.  It runs on an overlay copy of the system, in its own
namespaces, and cannot change the machine (HANDOFF 1.14.550).  The machine read 875 / 48
at 1.14.546: all 48 are fixed or explained in HANDOFF 1.14.547 (mostly the
machine leaking into the tests).  Run it again there.  A selection
(`--only N`, `--from N`) can cut a here-document and report failures a full
run does not: trust the full run.
