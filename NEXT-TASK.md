# First task for the next session

The steps for the machine are in **HANDOFF.md, "What to do next"** — one
list, kept there, so the two cannot drift apart (this file held a second
copy that stopped at 1.14.320).

## Still open in the tools, none blocking

  * webkitgtk gets WebKitWebDriver at its next regenerated build (1.14.498).
  * tty1's second login prompt: `--noissue` on the agetty lines (HANDOFF
    1.14.549).  Waiting to hear that it is gone.
  * "dhcpcd is already running": `network restart` was silent at 1.14.549.
    Only if it comes back.

## Run the test suite once, on the machine

    make check

In the sandbox it reads 896 PASS / 0 FAIL (1.14.553), and the same without overlayfs
(LFS_TEST_NO_OVERLAY=1).  Run it as root: as a user it
stops at once.  It runs on an overlay copy of the system, in its own
namespaces, and cannot change the machine (HANDOFF 1.14.550).  The machine read 875 / 48
at 1.14.546: all 48 are fixed or explained in HANDOFF 1.14.547 (mostly the
machine leaking into the tests).  Run it again there.  A selection
(`--only N`, `--from N`) can cut a here-document and report failures a full
run does not: trust the full run.
