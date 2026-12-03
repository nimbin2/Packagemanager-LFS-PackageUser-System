# First task for the next session

The steps for the machine are in **HANDOFF.md, "What to do next"** — one
list, kept there, so the two cannot drift apart (this file held a second
copy that stopped at 1.14.320).

## Still open in the tools, none blocking

  * services.stack is misnamed: it holds bash-completion, shell-env,
    linux-pam, shadow-pam, app-users, power and mytools as well as the boot
    services.  system.stack is now the whole machine; services.stack could
    be split or renamed.  The machine's progress file (services.done),
    BUILD.md and ~20 test references use the name: one release, all at once.
  * a plan does not put an update of an installed-but-too-old dependency in
    front of the package that needs it (vcs_versioning wanted packaging >=
    26.2; HANDOFF-history 1.14.314).
  * poppler: re-apply the reverted `cd` rule (the patches only "did not fire"
    because of the stale index cache, fixed in 1.14.262); diff every generated
    script before and after.  Do NOT `--regenerate` poppler first.
  * shadow's login.defs block overwrites `.orig` on a second run.
  * MIT-Kerberos configure transcript blocks (not in any stack).
  * claws-mail's calendar plugin is left out while 4.4.0 meets libical 4; the
    first release with upstream's fix (bug 4942) builds it again by itself.
  * webkitgtk gets WebKitWebDriver at its next regenerated build (1.14.498).

## Run the test suite once, on the machine

    make check

In the sandbox it reads 859 PASS / 0 FAIL (1.14.504).  On the machine the
blocks that need a package-user system have something to test against;
whatever fails there is a real list worth reading.  A selection
(`--only N`, `--from N`) can cut a here-document and report failures a full
run does not: trust the full run.
