# Next tasks

The tools have nothing open (1.14.627).  What is left happens on the
machine.  Tick it off here; HANDOFF.md keeps the history.

## Once: the old mytools away (by hand, 1.14.604 reply)

In the repo `git rm -r stacks/mytools stacks/mytools.sh`; on each system
the old command, step and record; then `make install` and
`packagemanager stack base --only systemtools --run` (make_beep and
nimgnu_tools).  `git rm stacks/modules-off.sh` too if it is still there:
`make install` names it.

## After a full run (1.14.607: 9h 48m, exit 0, health 9 of 9)

  * The bootloader entry is left to you on purpose
    (`lfs-helper setup-system -h`); then reboot and log in as n76310.
  * `make check` on the machine: the sandbox reads 970 PASS / 0 FAIL.
  * Did its builds get their cgroup?  Each build's log ends with one:
    `grep -rh '^# cgroup ' /usr/src/lfs-pkgusr/logs | tail -3` (from the
    host: under /mnt/lfs).  Nothing there: they ran without.
  * `ls -d /tmp/.pkgbuild-*` finds nothing: every build took its /tmp.
  * The apps in their sandbox: the player pushes, Signal, a download into
    ~/Shared.  `app_sandbox=no` in /etc/pkgusr/packagemanager.conf turns
    it off for all.

## On the new system, none blocking

  * tty1: is the second login prompt gone?
  * Mail: the old `~/.claws-mail` into u_claws-mail's home (by hand).
  * `mirror` on the real screens.
  * A snapshot, once the system is as it should be.

If a hibernation wakes to a black screen: wait a minute, then
`grep 'zzz:' /var/log/sys.log`; next try a wake with `nomodeset`.

## Offered, not started

  * No network during builds, as an opt-in per package.

Decided: the media stack stays on the svn book (the newest versions).
Done: usermanager -- the application accounts in a tool of their own
(1.14.609).  `packagemanager user ...` is gone: usermanager list / setup /
launcher / delete / purge ...
Done: one table layout for the lists (1.14.608).
