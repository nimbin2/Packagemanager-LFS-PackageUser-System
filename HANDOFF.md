# lfs-pkgusr — handoff

Tools for building Linux From Scratch and Beyond LFS as **package users**: one
account per package, so every file on the system has an owner, and
`packagemanager verify` can say what is installed and what is not.

Written for a **SysV** system (no systemd).  LFS comes from a grafted
SysV book (`lfs-sysvbook`: 13.1-sysv); BLFS from the **systemd** stable book
(13.1-systemd), with the svn book -- the **System V Edition** -- for the
pages that need SysV commands (media.stack `from-book svn`, elogind).

    all seven tools at 1.14.641  (lfs-backup has its own: 1.3.26)
    lfs               4d947ae
    lfs-helper        38933c6
    packagemanager    d854045
    usermanager       3b7ba2d   (1.14.609: the application accounts, out of packagemanager)
    blfs              4b0b89d
    lfs-phases        817f3f0
    lfs-kernel        5d716cf   (no version line of its own)
    lfs-backup        0aaf0f6   (1.3.26; replaces lfs-config)
    lfs-sysvbook      41d6aaa   (1.0.4)
    suite             973 PASS, 0 FAIL at 1.14.630; 1.14.631-641 ran their blocks only

**RELEASE RULE (1.14.461) -- every zip, no exceptions:**

    make stamp      # every stack file carries the tools' version
    make check      # the full suite, ~6 minutes; needs the books in
                    # /usr/share/lfs/books and /usr/share/blfs/books

and the message to the user carries the result line (`PASS: n  FAIL: m`).
A FAIL is fixed or explained before shipping -- never shipped silently.  Every
fix gets a test block built from the user's failure log.  The suite had not
been run for many releases; 115 checks had gone red unseen (stale text
slices, outdated expectations, and some real regressions), fixed in 1.14.461.
`SUITE_BLOCKS=1 bash test_lfs_crosschain.sh --from N --to M` names each block
in the output, so a FAIL can be traced to `--only N`.  Some blocks need
variables from earlier blocks: run a range, or the whole suite, to judge them.

**`BUILD.md` is the one document for building a whole system**, host to
desktop, with what to configure before each step. README.md points at it.
Keep it true: when a command or a config key changes, it changes there too.

`test_lfs_crosschain.sh` is the regression suite. It runs in pieces now:
`--list` numbers the blocks, `--from N --to M` or `--only N,M|<text>` runs
some, and a selection re-executes a generated subset (preamble + blocks +
summary) whose path it prints. rc.site now SKIPs when the book cannot have
it, so a clean run reads clean.

The full per-release history — 144 entries, every bug and what it taught — is
`HANDOFF-history.md`. It is worth grepping when something looks familiar; it
is too long to read.

---

## The state of the machine  (2026-12-04, 1.14.517)

One laptop (AMD Renoir, ThinkPad-class), two systems:

- **The old system** -- the host, in daily use, with tools from an older
  release.  Its `user list` still showed the old group layout: every
  application account in `install`, five in `video` without a camera line.
  The two `gpasswd` loops that fix it are in the 1.14.500 note's reply; not
  known whether they were run.
- **The new system** in `/mnt/lfs`, worked on from the host's chroot.
  Hostname `nimgnu`, collector prefix `nimgnu`, package prefix `p`, account
  prefix `u_`, main user `n76310`.  LFS from `13.1-sysv` (lfs default
  `development`), BLFS from `13.1-systemd`, with media and elogind from the
  svn book (the SysV edition).  Built through `setup-system`, kernel on its
  own ESP directory, **booted once**.  The stacks are built: wayland, media,
  sway, network, services, apps (LibreOffice, Claws Mail), tools, diag,
  vision (opencv 5.1.0, onnxruntime 1.32.0 from NuGet).

Application accounts on the new system: 17 made (browser, claude, chatgpt,
gemini, nrwgpt, grok, mercury, deepseek, github, git, codeberg, reddit,
discord, youtube, dokus, mpv, claws-mail), none in `install`, only discord
in `video`.  u_libreoffice is declared (1.14.501), not made yet.

---

## What the user asked, newest first

What is left to do is in NEXT-TASK.md -- one list, kept there.  Below:
each request and what answered it.

144. "no chance for a user to create its own cgroups?  job --memory 2G --
   sleep 20 / job: a job needs its own cgroup -- the cgroup files are
   root's"  -> 1.14.641.

143. "can we somehow add a command so i can easily do a command within a
   cgroup or a namespace? actually i want to do a rsyonc command which
   would be nice to do within a cgroup as i think id see the process in
   my bar then.."  -> 1.14.640 (job).  swbr's builds cell reads only
   /sys/fs/cgroup/builds (no option for the path): a `jobs` source in
   swbr is the user's repo -- offered.

142. "dosent appctl belong into the nimgnu_tools?" -> 1.14.639.

141. "its nice that its within the readme, can we add it to man/info page?"
   (Add a package or an account) -> 1.14.638.

140. "cgroups as explained are fine." (each application account in a cgroup
   of its own: what it uses, limits, stop/pause one as a whole).  And:
   "btw there still is something off with the update info" -- the stack
   list's UPDATES (base 1, network 1, media 9) beside --status (all
   current but webkitgtk); WHAT IT INSTALLED "-" for mpv, webkitgtk,
   btrfs-progs; "sdl3  sdl3-git  3.4.14  newer than book".  -> 1.14.637.

139. `packagemanager stack media update`: "not built yet: 30 (packagemanager
   stack build media --run)" beside --status "22 of 22 done, 192/192,
   behind: 84".  nimgnu_tools: "i think the info for "syswatch" is kinda
   irritating ... also check the other infos."  isolation: "we dont seem
   to be having our shared user in cgrous,- thats wanted?" (answered; per-
   account cgroups offered).  "do we have a clear info on how i would
   install a new package? ... the same for users? ... so that i easily can
   add something also i wasnt using it for a month or so.."  "if i press
   ctrl+c while the packagemanager script is running i get an ugly python
   error".  "ran late-deps commands,- so we are good now?" (yes: cmake/git
   is docs-only).  -> 1.14.636.

138. "maybe add a script to my scripts so i can easily see which cgroups
   or namespoaces are in use (and similar system infos)."  -> 1.14.635.

137. `packagemanager info shadow` at 1.14.633: "AttributeError: 'tuple'
   object has no attribute 'lstrip'" (the built row).  "also is it
   possible that the sandboxing makes a problem form my browser
   functionality of piping a video into mpv-extended? thats not working
   naymore for youtube or arte or similar.."  -> 1.14.634.

136. "packagemanager info shadow ... that info is trash btw.  dont run the
   suite if not rewuired." -- about was BLFS's opening note ("Shadow was
   indeed installed in LFS and there is no reason to reinstall it ..."),
   required said Linux-PAM without saying it is here, the account row
   wrapped "129 / file(s)", nothing said what it installed or when.
   -> 1.14.633.

135. "what about that last opetional features message? ... is it someting
   i shall care about? why ist it part of the setup system? why
   constantely inform? missing something?" -- it ended every stack run
   that did anything, unasked.  -> 1.14.632.

134. "lets use pulsemixer instead. also provide a command for purging the
   pavucontrol" -- pavucontrol stopped on cairomm-1.16: the auto-repair
   put -Dbuild-tests=false in front of the page's -D build-tests=true,
   meson took the last, and the retry failed the same way.  -> 1.14.631.

133. "lets maybe just name wifi files "wifi_0001 wifi_0002" and so o ... so
   we get the real name through the config file itself"; "please explain
   to me what the user-service command is actually used for ond if or
   weather it is usefull and good idea at all"; "maybe in further runs dont
   run the full suite if not required!" -- releases now run the blocks a
   change touches; the full suite only when it reaches across tools (or
   the suite file itself changed).  -> 1.14.630.

132. "its working. but its kinda sad that in the microphone test commmand i
   dont see the "###" volume bar".  And: a setuid "user-service" C program
   for webcam, microphone, audio-service (bluetooth later), "needs to be
   secure", "maybe the commandinterface gets kinda clean?" -- answered:
   the tools elevate themselves; audio-service is `audio`; microphone,
   webcam, wifi, cursor --system, bluetooth later.  -> 1.14.628 (the bar),
   1.14.629 (user-service, audio).

131. "maybe rename audio-start to audio-service or so..."; and the mic:
   "spa-acp-tool -c 2 info: failed to probe card: File exists", wireplumber
   "SPA handle 'api.alsa.acp.device' could not be loaded ... Failed to
   create 'api.alsa.acp.device' device".  EEXIST is ACP's answer for a card
   UCM calls Linked (part of the HDA card's setup); the HDA card runs
   without UCM here (analog-stereo), so the mic was on neither.
   -> 1.14.627.

130. "all good here? mic says the same" -- the systemtools run was clean
   but for "WARN root: 1 process(es) the build left running -- stopped
   with it": pm-install's own man-page refresh, killed with the build's
   cgroup.  The mic: "nothing here keeps it out"; wireplumber's reason
   went to /dev/null (audio-start).  -> 1.14.626.

129. "idk which command installed the microphone script, and that command
   i pasted [stack tools --status --full] is not telling me anything about
   what it actually installs" -- --full listed book packages only, and
   told to run --status from --status.  "maybe we should add pavucontrol
   to a stack now".  And `microphone enable` after audio-start stop/start:
   "no card for it -- the server's cards: alsa_card.pci-0000_c4_00.1,
   alsa_card.pci-0000_c4_00.6".  -> 1.14.625.

128. "mic seems to still have a problem" (pipewire: no source and no word
   of card 2), "i think the health command still thinks im booted from
   NimGnu-dev? something is off there", "the problem was that i manually
   swapped the files from NimGnu-dev to NimGnu dir in /boot".  kernel.local
   (the chroot build's) said NimGnu-dev, now the old system's kernel, with
   a hand-written menuentry; `lfs-kernel` planned "It REPLACES what
   /boot/efi/EFI/NimGnu-dev/vmlinuz boots".  -> 1.14.624.

127. "so we somehow need to fix that ... eather keep them separated but add
   ~bin first in path or merge ... important is that the install of the
   whole system works here too."  PATH was /usr/sbin:~/Data/bin:/opt/rustc/
   bin:/usr/local/bin:/usr/bin: ~/bin not in it.  The old system had
   ~/bin -> Data/bin; the app-users step made ~/bin a directory before the
   restore, which left the link out (right).  Kept separate: ~/bin this
   system's launchers, ~/Data/bin the user's.  -> 1.14.623.

126. "the defaults user .config dir belonged to root ... is the backup
   apply script doing something bad here?" -- no: lfs-backup gives the
   dirs it makes in a home to the user; sway-session's `mkdir -p
   ~/.config/sway` as root did it.  "the mirror script should place the
   mirrored window on workspace 10 by default."  "how can i propperly
   check that namespacing and cgroups are working" -- answered with
   commands; the u_youtube launcher ran without app-sandbox (its ps line).
   -> 1.14.622.

125. "cant we auto set it up so its working" -- pipewire routes every
   account (five sink inputs at once, ALSA's default is PipeWire), but
   `microphone default` as root: "no sound server reached as root", and
   as the user: "no source on the mic card (acppdmmach)".  -> 1.14.621.

124. "we miss the seatd daemon now somehow on the new system ...
   seatd-n76310: command not found ... im back on my old system as i
   cannot start the wayland session on my new one" -- the zzz/microphone
   changes of 1.14.618/619 changed stacks/systemtools/, so cfg systemtools
   ran again (its cfg md5); step 2 REMOVED the root-owned wrapper, the
   build failed after it, and sway had no seat.  Also asked whether the
   UUIDs are wrong: lsblk -f shows filesystem UUIDs, resume= uses the
   PARTUUID.  -> 1.14.620.

123. "im not sure if we can make use of plain alsa and play audio from
   different applications/account users ... if this is not possible with
   plain alsa we should switch to pipewire instead" -- not possible: the
   first program holds the card, dmix cannot cross the sandboxes' own SysV
   IPC.  And on hibernation: "i already made the new system my default
   system" (default_selection "NimGnu from" = p6), so 1.14.618's warning
   was wrong there, and the reason it did not resume is still open: zzz
   status now shows it.  -> 1.14.619.

122. "my computer just hibernated as battery was below 1% ... when pressing
   power button again we booted up normally, and did not resumed" -- the
   log is the OLD system's (root=/dev/nvme0n1p7, 7.3.9, its own resume=):
   rEFInd booted its default, the image of the new system (p6) waited, and
   the old one mounted p8 (data), which the hibernated one has open.  Told:
   do not resume it now -- mkswap its swap file from the old system, or
   boot p6 once with noresume.  -> 1.14.618.

121. "something is off with what a shared user can access! ... su -
   u_claude; ls /home/n76310/Data/Documents/ ... a big security flaw" --
   the accounts' homes are 0700 (1.14.315), the main user's was never
   touched: useradd -m under LFS's login.defs (UMASK 022, no HOME_MODE)
   makes 0755.  -> 1.14.617.

120. "still the setting is not doing a difference for the script, but for
   the command!" (+21-27 is the good range) -- `test` said "no slider":
   arecord -L lists only devices with a hint, and the lines had none.
   "the wrong one is getting picked by default from my browser": WebKit's
   GStreamer, on ALSA alone, lists the cards' hw devices (card 1's jack
   mic first) -- never "default", never softvol -- and app-sandbox's
   --unshare-ipc keeps dsnoop from sharing.  The answer there is a sound
   server: AUDIO=pulse (pipewire + wireplumber + pipewire-pulse), the
   default source and its volume with wpctl.  Explained; not switched.
   -> 1.14.616 (the detection).

119. "i am not able to increase or decrease the capturing ... PDM
   hardware-gain?" -- the ACP70 driver writes PDM_MISC_CTRL_MASK 0x18 into
   ACP_WOV_MISC_CTRL (0x2C5C): bits 4:3, the 2-bit PDM gain, at its
   maximum (read on the machine: 0x18, gain 3).  The mic card has no
   control.  Louder is software: softvol over dsnoop ("intmic", given for
   /etc/asound.conf); the slider worked through `default`, but "not for
   our microphone script" -- `test` recorded from plughw:.  -> 1.14.615.

118. The answers: logs step ran (6 files 640 root:root); the archive is
   12-19 23:43 (copied to the new system 00:13); the dry restore now says
   wkview "IN USE HERE (20 of 53 differ)" -- the hand copy.  Restore writes
   app files as the account (dirs 700, ids from the new passwd), so the
   archived copy itself was the logged-out one: made with the browser
   running (the 1.14.607 run's notes say the same of that archive).
   -> 1.14.614: create refuses while an app account runs.

117. "im booted in my new system" (12-20, kernel 7.3.10, 1.14.612 build):
   youtube again not logged in -- copying the old
   ~u_youtube/.local/share/wkview/default/ fixed it (asked: the archive's
   date and whether u_youtube ran during `create`, and setup-system's
   step-8 line for u_youtube); no sound (Speaker/Headphone [off] in amixer,
   "Restoring volumes... FAIL" at boot: no asound.state on a first boot --
   unmute, `alsactl store`); `packagemanager errors` said only "No
   install/update run recorded yet"; /var/log/*.log 0644.  -> 1.14.613.

116. "Ok so think if we should do anything else before the next run and do
   so." -- 1.14.612: what changed since the last full run (1.14.607)
   checked against what the run needs (usermanager reaches the tree:
   TOOLS line and sync-tools; every subcommand of the four Python tools
   parses -- 139 of them); the one gap was the network: git sources and
   systemtools' downloads now get the retries tarballs and lfs-kernel
   already had.

115. "Now check for duplicated code over the scripts" -- 1.14.611: every
   function and every run of lines compared, in each tool and across
   them; each copy merged, the copies tools must carry held identical.

114. "I'll do a new full build of the system. So before I do it please
   cleanup all scripts, make sure they are perfectly build." -- 1.14.610:
   pyflakes and shellcheck over every tool, every real finding fixed, and
   a suite block that keeps it so.

113. "what do you think about splitting the packagemanager tasks and user
   tasks in two separated scripts? so we have packagemanager and
   usermanager (which can be just bash id guess)" -- advised Python (the
   code moved as tested, not rewritten), `user app-lines` to `stack
   app-lines`, no forward for `packagemanager user`; "check" -> 1.14.609.
112. "One table layout" chosen of the two offers -> 1.14.608.
111. "the media stack shall get installed from svn (need newest versions
   there..)" -- the offer struck, recorded as decided.  "what about the
   other tasks? can we do something now" -- asked: the table layout (not
   the network opt-in) -> 1.14.608.
110. The fourth full run (12-19, from scratch with 1.14.607): exit 0 after
   9h 48m, health 9 of 9, 17 files from the backup.  Not booted yet.
109. A perl module's install in the fourth run (perl-file-sharedir-install):
   "are thoose warnings ok? ... it says 'update' but actually its the build
   of the system" -> 1.14.607 (three defects); "update" = installed in
   another version and replaced (LFS's own chapters, a stack's git) --
   explained, unchanged.
108. The third full run (12-18) stopped at step 6 after 2h 31m: the
   linux-firmware clone was cut off ("curl 56 Recv failure: Connection
   reset by peer", "early EOF"), and lfs-kernel said "Fix FIRMWARE_ONLY
   above" -- nothing in the config.  -> 1.14.606.
107. "the lfs-backup is not propperly backing up the youtube user (im not
   logged in ...) we are missing a dir or so (same for the gemini)" --
   the Browser's README: cookies/history/logins in
   ~/.local/share/wkview/<profile>/, cache in ~/.cache/wkview (safe to
   delete); [app:homes] takes the first, so no dir is missing.  Asked for
   the dry restore (--only homes) and the archive's manifest units: IN
   USE HERE (mv wkview wkview.old, restore again), waiting for the
   account (--account bard=gemini), or not in the archive.  No answer yet.
106. "if there is anything you want to do before the next run, do it
   now." -> checked: the kernel (USER_NS is a `need` in kernel-sway.sh),
   Signal in the sandbox (extracted, no FUSE), WebKit's own bwrap inside
   app-sandbox (works); found the tools' first install failing under
   pipefail -> 1.14.605.
105. "nimgnu_old -> bash: /root/mount-nimgnu_old.sh: No such file" -- the
   user's own alias (no tool defines it); [root:shell] carries root's
   .bashrc/.bash_aliases, not other files in /root, so the script stayed
   behind.  "i still have the mytools command ... bash commands to remove
   the old stuff (no fix in packagemanager for that! as mytools will not
   exist in future.)" -> commands given; 1.14.604 takes the mytools-only
   migration of 1.14.603 out again.
104. The chroot's builds had their cgroup (p_tesseract-in-36.256: 11m01s,
   14.4 cores, peak 5.5 GiB) and left no /tmp.  "a systemscript make_beep
   ... the defaultuser and the root user can use ... an arg for the
   length, the pause and repetition"; "im not happy with the name mytools
   ... nimgnu_tools or whatever" -- asked how far: "Named after each
   system" -> 1.14.603.
103. The second full run (12-17): `lfs run --setup-system` exit 0 after
   8h 42m (real 522 min, user 3814 min); health 9 of 9; the merge took 13
   files from the backup (~/.bashrc, the sway config, /etc/profile,
   /etc/vimrc, sshd_config and the host keys), fstab merged, none left
   as .new.  "WARN Installed. Refreshing mandb in the background... why is
   this even a warning" -> 1.14.602.
102. "so what about the next tasks, all done? can we clean that file?" --
   yes in the tools.  NEXT-TASK.md rewritten as the one short list of
   what is left on the machine; this section's old steps (12-04: the
   chroot's stack runs, Wi-Fi, the sway exec line) were done or
   overtaken by the fresh full run of 12-16, and are gone.
101. The machine's make check of 1.14.600: 941 / 14 (12-16) -> 1.14.601:
   Python's output order, syswatch on the real power files, EUID=0;
   modules-off.sh left in the repo (git rm).
100. "maybe before the next full run we can finish some next tasks" -- the
   one that mattered for the run: its builds (in the chroot) had no
   cgroup -> 1.14.601.  The rest are checks on the machine.
99. Step 2, my call as asked: a build's own /tmp, /var/tmp and /dev/shm
   (1.14.600).  The network stays during builds (cargo/go/meson fetch);
   told the user why, and that it can come as an opt-in later.
98. "Almost sounds like cgroups are not needed for shared users ... I don't
   really want to limit their memory" -- agreed, skipped.  "Namespaces for
   apps.  As long as the normal functionalities keep working (shared dir,
   shared desktop and so) and it needs to stay easy clearly configurable.
   I'll let you implement both before I do the next full run, so for
   being true better you decide on what's next."  -> 1.14.599 (apps),
   then build namespaces.
97. "As we are able to run the build script completely I think it's time to
   think about namespaces and cgroups" -- proposed: 1 a cgroup per build,
   2 namespaces for builds (private /tmp, no net, own pids), 3 app
   accounts (cgroup + bubblewrap).  "Ok, just if there is nothing
   important in the next tasks ... I'm mostly interested in 3. For having
   isolated memory I'd guess".  -> 1.14.598 (step 1).
96. The user's dmesg after 1.14.596: `zzz test` at 1029 s came back whole
   (Wi-Fi reconnected).  A real `zzz hibernate` (ACPI S4) at 1099 s WOKE --
   they ran dmesg in it -- but "mt7925e: Message 00020015 (seq 7) timeout
   ... Hardware became unavailable upon resume ... wiphy_resume returns
   -110 ... failed to restore async"; the driver reloaded its firmware,
   cfg80211 had closed the interface.  -> 1.14.597.
95. Hibernation on the host: zzz hibernate powers off; at power-on "a few
   lines" then black, mute LED lit, forced off.  The report: resume=
   259:7 offset 533760 (right), mode platform, NOTHING in kern.log/sys.log
   between the boot before (12:40) and the one after (12:42) -- no going
   down, no wake-up (forced off within ~1 min, btrfs commits every 30 s).
   The test commands I gave (echo test_resume ...; zzz hibernate; echo
   platform) were "kinda trash".  -> 1.14.596.
94. After the mytools step on the host, `cursor` works: "wokring, but im
   getting asked each time for a password ... allow it the default user
   always"; "a command that shows me all of thoose scripts we have
   (mirror, cursor, ...) and what they do".  -> 1.14.595.
93. "idk why we have the udev rule in the first place, so im gonna remove
   it" (not ours: app-users does not write it).  "cursor dose not change
   the cursor ... also not if i relaod sway" -- `cursor -h` showed
   1.14.562's help: the host's /usr/bin/cursor was never reinstalled.
   mirror: "as soon as u plug in a display it will get a new workspace.
   so the mirror failed".  app-users printed twenty bare "access:" lines.
   -> 1.14.594.
92. After the 1.14.592 fixes in the chroot (passwd root, net-wifi rerun,
   new bashrc; CHROOT back): "help me properly with that" (the udev mic
   rule, the kernel options) -- "maybe make the CHROOT orange."
   -> 1.14.593.
91. The new system's first boot: `su` fails -- "The password hash "x" is
   unknown to libcrypt"; "Starting wpa_supplicant ... FAIL"; "the bash
   prompt does not say CHROOT anymore"; "make sure that the buildsystem
   script works properly so those errors are not happening anymore".
   -> 1.14.592.
90. Before the first boot: /etc/bashrc.new beside /etc/bashrc -- "which
   bashrc shall i take?"; boot-entry printed the config's name and path
   run together.  -> 1.14.591.
89. The full run: `time lfs run --setup-system` -- exit 0 after 8h 54m.
   The merge took /usr/bin/sway-session from the backup (the old system's
   copy over this version's step); health: "1 .new file(s) wait in /etc"
   with nothing saying which.  "any sanity check i should do?"
   -> 1.14.590.
88. "the cursor is not working as it seems like everything sets its cursor
   on its own ... set the cursor before sway so everything has to use the
   bigger cursor size"; zzz hibernate "no resume= on the kernel line" after
   `lfs-kernel boot-entry --run` -- the host boots a refind.conf menuentry
   (options inline), its refind_linux.conf was empty and stayed empty, and
   boot-entry read the newest config-* (7.3.8: no hibernation) while the
   running kernel has it.  -> 1.14.589.
87. setup-system's bootstrap asked "append a loop to /etc/profile ...
   [Y/n]" at night; "inform at the end maybe or provide a command to see
   what was overritten/merged"; the cursor tool (asked before: `cursor`,
   1.14.562); "an easy splitscreen command" instead of wl-present and a
   click.  Done by the user: syslog, gitsync `~`, uid 1000 on the host,
   mpv-extended.  -> 1.14.588.
86. `lfs run --setup-system` fresh-build summary: "im missing the option to
   set the backup file to restore" ... "defaults to /root".  -> 1.14.587.
85. "paths with a version in them ... can we somehow properly handle it,
   so we also apply it if its a newer version and the package requests
   it."  -> 1.14.586.
84. Review of the export: GLES under nimgnu_gles while the directory is
   p_libglvnd's own -- "is it possible that the lfs-helper export-groups is
   haluzinating groups? ... should export the groups of the actual system".
   -> 1.14.585.
83. "shouldnt we just do the backup apply at the end?"; "is there any
   reason we leak all the install files into the /tmp/packagemanager dir?";
   fcron "still crashing" with the systab moved away (systemctl start fcron
   && fcrontab -z -u systab behind the systemctl shim); "the tmp dir is
   trashed!!!" (xdg-p_* for every package user).  -> 1.14.584.
82. "id rather like to pass the path from my host where i have the backup
   stored, so its an optional field in the config"; "fcron still
   struggling": configure line 127 /var/spool/fcron/systab.orig
   Permission denied (root:fcron 600, restored by the backup before fcron
   was built).  -> 1.14.583.
81. "add an arg to lfs run so we automatically execute lfs-helper
   setup-system --run when entering the chroot ... time lfs run ... keep
   the password in memory from beginning on ... (if bad idea just print a
   fat reminder at the end)".  -> 1.14.582.
80. --status clean now; mpv-extended still "does not exist" with the hub
   there (restored without refs/); "building now: popt" with no run; "we
   are having an id problem": n76310 is 10316 on the host, 10083 in the
   chroot, the data partition reads as p_popt's -- "i want the default
   user to have the id 1000 on host and chroot".  -> 1.14.581.
79. "the numbers seem off" (sway 1/1, tools 0/0, totals with deps no run
   builds), "--status ... the last part (to build) is not clear"; the
   mpv-extended clone: /srv/git/mpv-extended.git not on the new system
   (dev-sources.conf came from the backup, the hub did not).  -> 1.14.580.
78. A full run: 7 failed (mpv-extended clone, shadow-pam, app-users,
   fcron, net-wifi, dmidecode 502, vcam -- the user's code); "the number
   increases slowly" (deps); "7 failed but i see only fcron"; shadow
   behind vs info current; "is the system in a happy state?"; a proposal
   for collector groups before installs.  -> 1.14.579.
77. "llvm ... current" while llvm compiled (whereis clang: /etc/clang
   only); the overview showed 0 done and no run during setup-system's
   llvm build.  -> 1.14.578.
76. The overview: 22 failed -- 20 app entries (/etc/pam.d/su, before
   shadow-pam), shadow-pam, app-users, net-wifi, fcron, mpv-extended;
   errors said only "again: ..." ("idk how we get better logs"); two runs
   at once.  The user restarts from the chroot_done snapshot.  -> 1.14.577.
75. "we need extra account for the mini and big version" (the webcam was
   mini's too); "a nice overview ... which stacks already run (how many
   installed /failed per stack)"; webkitgtk compiled before sway;
   mpv-extended failed on mpv.  -> 1.14.576.
74. "setup-system --run is getting interrupted twice": the passwords
   (step 2) and the merge (step 4), while the user slept; then the ESP
   directory question (step 6).  browser-big needs the webcam.  gitsync
   warns about `~` in [app:homes].  -> 1.14.575.
73. Stack run (12-12): 124 entries failed from 00:59 on -- /dev/null an
   empty regular file, right after gdk-pixbuf (its check wrote over it).
   xcursor-themes and xorg7-font asked for dirs the export names; Xorg
   Fonts' retry stopped on `mkdir font`.  ffmpeg failed earlier (00:23) on
   linux-pam: its log is still to read.  mpv-extended (the user's own)
   replaces umpv, with a dev source.  -> 1.14.574.
72. Setup-system step 4 (12-11): the fstab screen showed the raw backup
   diff, the result of m only after m -- "kinda hard to see whats actually
   getting taken"; the user edited the .new.  The SwBr chat: trigger the
   critical action on time left (45 W on all cores empties 1 % in ~40 s).
   util-macros: www.x.org 503, the LFS and conglomeration mirrors 404 ->
   libglvnd, mesa, xwayland stopped.  -> 1.14.573.
71. "its not clear how we do power management ... (think powering off is not
   the best way)".  Asked: power button -> nothing; hibernation yes, swap
   file 32G; battery 1 % -> hibernate.  SwBr (the user's bar,
   git.christianimmanuel.de/sway/SwBr) has its own battery levels and an
   alert_cmd that its advanced example sets to poweroff at 1 %.  Found: the
   boot entry said root=UUID= to a kernel with no initramfs.  And "why dont
   we see lfs-helper setup-system --run" on chroot entry -> 1.14.572.
70. The host's /dev/null: "-rw-rw-rw- 1 root root 43 Dec 11 10:49",
   "sh: line 1: cmus-remote: command not found".  restart/snapshot restore
   refuse with the chroot mounted; most likely the old tree was cleared
   with rm -rf while /mnt/lfs/dev was still a bind mount (my stop advice
   killed the processes but did not say `lfs build-system chroot unmount
   --run`).  Advised a reboot.  -> 1.14.571: builds refuse broken /dev.
69. Fresh build: "parallel jobs for builds: 23" stored MAKEFLAGS=23 ->
   binutils-pass1 ": invalid option -- '2'"; the failed step tracked 30115
   files of $LFS/build -> 1.14.570.  User set -j23; binutils passed;
   gcc-pass1 failed in -fself-test: "/dev/null:1:3: error: expected ...
   before ':' token" -- the host's /dev/null has content (a regular file?).
   Asked them to check it.  Next: a /dev sanity check before builds.
68. Fresh install from the beginning (12-11).  Reviewed the user's two
   collector exports (host's and last run's); merged into one from the
   old file: /usr/share/icons and below -> nimgnu_icons (vim kept only
   vimfiles: p_vim, p_cmake), /etc/rc.d/init.d -> nimgnu_init-d (the
   bootscripts left nimgnu_systemd), nimnu_gdb and the // and .// lines
   gone, openssl->ssl, fontconfig->fonts, docbook->xml, perl 5.42 -> 5.44,
   /opt/rustc-1.93.1 -> /opt/rustc, the 12 directories the last run asked
   about added, members unioned.  -> 1.14.569.
67. cui.ilst was 120 NUL bytes then "%GLOBALRES%/adrbook.png"; llvm-config
   is p_rust's.  Reproduced: `su -c` starts the build in its own session,
   Ctrl+C kills su's shell only ("Session terminated, killing shell...")
   and make/ninja go on; the next run builds beside them -> 1.14.568.  The
   user's listing (12-11) showed one build (opencv), then they killed all
   in the tree.  Advised: restore a snapshot from before the first Ctrl+C
   on this tree, with 1.14.568.  The central log rounds stay per round:
   the repair gate and the swallowed-error check read $log per round.
66. Step 7 still running (12-11), several entries failed with -k: fcron
   (configure needs root: `fcrontab -u`), libreoffice ("Cannot parse
   line .../workdir/UIConfig/cui.ilst:1"), check net-wifi (ran before
   blfs-bootscripts: no wpa/dhcpcd services; nf_tables), cfg shadow-pam
   (no /etc/shadow at all -- pwconv made it; no /etc/pam.d/su), app
   libreoffice.  fcron's setid report compares "-" literally ("still reads
   '755 root:p_fcron', not '- root:p_fcron'").  "how can i see all the
   errors ... ctrl+c?" -> 1.14.567.  The log scan given to the user used
   "!!" in double quotes: interactive bash expanded it to `make install`.
   Many central logs are 0 or 17 bytes (llvm-all.log 0, elogind-all.log
   17): something overwrites them after the build -- not yet found.
65. Step 7 on the tree (12-10): elogind "md5sum check failed" (expected
   d3b4ee92..., got fa52f19f...) with no fetch line; "u might have
   interrupted the prev build" -> 1.14.566.  The user's build.env holds
   their own MAKEFLAGS=-j13 (old laptop, carried by the backup); told how
   to remove it.
64. The tree's kernel build (12-10): "why do we have that -j14 here? ...
   im on newer one now! nproc 24 ... recheck if we somewhere reduce the
   cores cause of ram or so" -> 1.14.565.  Nothing lowers the count by
   itself; three numbers were carried from the old laptop.
63. `packagemanager info` on the old host (12-10): "WARN The BLFS book in
   use does not match this system's init ... system : systemd" on a SysV
   machine, then "could not save the answer; it will ask again"; the pip
   modules and p_pkgusr "not installed"; p_n76310 "$name-1".  And
   `man lfs‐pkgusr` -> "No manual entry" (the name copied from SEE ALSO,
   U+2010 hyphens) -> 1.14.564.
62. Restarted the tree from snapshot at_llvm (chapters 5-6) (12-10): the
   restore refused (dev/proc/sys/run mounted) in a red block, then
   "rm: cannot remove '/mnt/lfs/swap/swapfile': Operation not permitted";
   "a colored tag at the start (like INFO WARNING)"; "in the man/info page
   ... how to create a system, quick one and detailed one" -> 1.14.563.
   The tree's /root was cleared: the backup archive goes into it again
   before setup-system.
61. Step 7 on the tree (12-10): "will this get recompiled later on?"
   (freetype2's expect= failed: no brotli), "a script/program that
   propperly increases the size of my cursor on the fly ... as close to the
   root that handles the cursor as possible", "we need man or/and info
   pages" -> 1.14.562.
60. "the lfs run command dose not seem to sync all tools?" (12-10): setup-
   system step 1 ran the five cfg_conf-* steps, step 5 then said "These
   tools differ from the copies on the host" -- the copies were current
   (gen-chroot-scripts' install_helper), the stamps were not -> 1.14.561.
59. "think it would be good to get the syslog running" (12-10): the
   generated sysklogd script has no syslog.conf -- 8.81.2 has its own
   anchor and no step named it -> 1.14.560.  On the tree: host
   `lfs build-system gen-chroot-scripts --run`, then setup-system (step 1
   runs the five new steps); old system: cp the tree's syslog.conf,
   restart sysklogd.
58. "my cron job was not running last two days" (12-10, old system): fcron
   ran, systab.orig had the run-parts lines, but no compiled table was
   ever written -- /var/spool/fcron p_blfs-bootscripts:nimgnu_cron 775,
   /etc/fcron.{conf,allow,deny} p_fcron 640 -> 1.14.559.  Open: no
   /etc/syslog.conf on the old system NOR the new tree (LFS 12.4 puts it
   in 8.81.2 "Configuring Sysklogd", sysklogd's configure phase) -- asked
   for the generated sysklogd script and its log.  /etc/cron.daily/gitsync
   (the user's) parses backup.conf itself and warns on `~`.
57. The reinstall onto nvme0n1p6, in the chroot (12-10): build-all's end
   said init-accounts, the banner setup-system; step 2 made n76310 and
   asked no password; step 3 said "this system's: ?" and printed
   `install: invalid user ''` per /srv/git file (^C) -> 1.14.558.
   Resume: make install on the host, `lfs build-system chroot enter`,
   `lfs-helper setup-system --run` (step 2 asks n76310's password).
56. "pass me the commands for the backup and the new installation. i will
   install on nvme0n1p6" (12-10) -> 1.14.557.  Root is nvme0n1p7, data
   nvme0n1p8 (/mnt/data, bound onto ~/Data), ESP nvme0n1p1 (EFI/NimGnu).
55. "i mount the data dir where i have my git projects and bin dir, which i
   at the end link over to my home" (12-09; fstab: nvme0n1p8 on /mnt/data,
   /mnt/data/Data bound onto ~/Data; ~/bin -> Data/bin/, ~/Git -> Data/Git/)
   -> 1.14.556.  The machine's ~/.local is root's (the launcher writer):
   `chown n76310: ~/.local ~/.local/share` once, the tools no longer do it.
54. "recheck the backup script ... youtube and gemini login credentials ...
   the light version [of the vim colour scheme] was missing (without
   making individual fixes)" (12-09) -> 1.14.555.  Before the reinstall:
   `lfs-backup uncovered` and `lfs-backup list` on the old system, then a
   fresh `lfs-backup create --run`.
53. "i dont realy understand that last message ... espacially the python
   and pearl part" (12-09) -> 1.14.554.
52. Closed (12-09): WebKitWebDriver is installed (/usr/bin, p_webkitgtk,
   2.54.4 regenerated since 1.14.498); the dhcpcd "already running" was a
   one-off (`network restart` silent).  --noissue applied to tty1-6.
51. 1.14.552 on the machine: 896 / 0, clean but for four "BLFS default
   book -> 13.1-systemd (the host's)" lines (12-09) -> 1.14.553.
50. fallback run on the machine: 895 / 0 (12-09); "so we can move on" ->
   1.14.552: the suite's noise.
49. make check on the machine with no overlayfs: 885 / 55 (12-09) -> 1.14.551.
48. "should we let agetty watch the network and create the issue file?"
   + "recheck the make check command so nothing bad can happen!" (12-09)
   -> 1.14.550: the suite runs in its own namespaces on an overlay copy.
47. make check as n76310: 870 / 30 / 3 SKIP (12-09) -> 1.14.549.  Agetty
   answered: util-linux 2.42.2, no /etc/issue -> --noissue in inittab.
   `network restart` printed nothing (no dhcpcd warning this time).
46. make check stuck after "lfs asks packagemanager what the new system
   needs downloaded" for over an hour (12-08) -> 1.14.548.
45. make check on the machine: 875 PASS / 48 FAIL (12-08) -> 1.14.547.
   Agetty answered: diagnosed (no/dynamic /etc/issue + network event),
   static /etc/issue suggested, `cat -A /etc/issue` asked.  dhcpcd WARN:
   still no `network restart` output.
44. "next tasks", no claws calendar (12-08) -> 1.14.546.
43. services.stack split into base + services (12-07 23:56) -> 1.14.545.
42. open tasks + umpv only for youtube/dokus/mpv (12-07 23:22/23:34)
   -> 1.14.544.  Asked: what to call services.stack's parts.
41. one umpv socket for all accounts (12-07 22:20) -> 1.14.543.
40. browser's answer: u_youtube has no config (12-07 21:16) -> 1.14.542.
39. umpv from the browser; git-nimbin missing (12-07 17:43) -> 1.14.541,
   umpv output asked for.
38. cups configure: own 0444 /etc/pam.d/cups (12-07 17:02) -> 1.14.540.
37. Signal run: libcups, own ~/bin/signal (12-07 13:50) -> 1.14.539.
36. Signal (12-07 12:39) -> 1.14.538; agetty output still to come.
35. tty1 double prompt, again (12-07 11:21): the inittab sed (drop
   --noclear) cleared the boot log -- not wanted.  Told: put --noclear
   back; sent diagnosis (inittab tty1 lines, cat -A /etc/issue,
   issue.d, /run/agetty.reload, agetty start times).  Suspect: agetty's
   reload reprint (\4/\6 in issue -> netlink when wifi comes up), which
   with --noclear lands below the first prompt.  No code change.
34. lfs-kernel layout, colour (12-07 10:14) -> 1.14.537.
33. git-nimbin; enable output; kernel.local over ESP (12-07 09:50) -> 1.14.536.
32. ~/bin/git hid git; btusb built in (12-07 00:18) -> 1.14.535.
31. private browser, btusb off, tty1 prompt (12-06 22:59) -> 1.14.534.
30. no ~/bin/image_to_text (12-06 16:12) -> 1.14.533.  Waiting: the end
   of `packagemanager stack vision --run` (which step stopped it).
29. vision run output + image_to_text as n76310 (12-06 04:12) -> 1.14.532.
28. OCR as before (12-06 03:41) -> 1.14.531: tesseract, image_to_text.
27. "who relies on rust" (12-06 03:28) -> 1.14.530, deps --reverse.
26. webkitgtk/woff2 + app-users skipped (12-06 03:14) -> 1.14.529.  Told:
   app-users again, freetype2 probe, remove woff2 if nothing links it.
25. late-deps after the 53 rebuilds (12-05 16:33): 18 more listed, all
   from rebuilt deps -> 1.14.528.  Open: webkitgtk woff2 probe fails (asked
   for ldd + links output); leds/syswatch steps not run yet.
24. links output (12-05 11:35/11:38): rust->libreoffice, glibc empty;
   whole-system tree wanted -> 1.14.527.
23. "an update must not break" (12-05 11:15) -> 1.14.526: link graph,
   `links`, follow-up rebuilds.  For the woff2 state now:
   `packagemanager rebuild-needed --run` (rebuilds webkitgtk, then drops
   woff2's 1.0.2 libraries).
22. woff2 broke webkitgtk (12-05 10:40) -> 1.14.525.  Waiting: did a copy
   of libwoff2common.so.1.0.2 turn up, or is webkitgtk being rebuilt?
21. --run asked again (12-05 03:26) -> 1.14.524, no "now?" after --run.
20. update layout + svn deps (12-05 02:46) -> 1.14.523.  The 10 "newer
   here" should now read as current (from svn); woff2 is the one update.
19. tty1 login prompt twice (12-05 02:24): diagnosis steps sent (agetty
   reload + --noclear?); no change yet.
18. update downgrades (12-05 02:24): 11 packages newer than the book were
   planned backwards -> 1.14.522 (ahead bucket, --downgrade).
17. migrate-scripts (12-04 18:11): the 6 left were 5 stack git entries
   (+ libdisplay-info, adopted) -> 1.14.521.  gst-plugins-rs's git script
   was swapped for the book's: restore install_gst-plugins-rs.bak.
16. migrate-scripts (12-04 15:45): 207 "hand-merge" scripts, none edited
   -> 1.14.520 (split checksum line).  Told: Ctrl-C out of the vimdiff
   round, install, dry run again; expect the hand-merge list near zero.
15. poppler (12-04 15:01): late-deps --rebuild stopped on poppler's
   `make prefix=/usr install` (poppler-data's half, run in the ninja build
   dir).  1.14.519 fixes the generator.  Told: `packagemanager update
   poppler --run --regenerate` (an old .edited sibling from the hand fix
   would keep the broken script), then `late-deps --rebuild --run` (19 left).
14. syswatch (12-04): the management service exists (1.14.518).  The user
   takes a message to the SwBr chat: swbr drops its battery levels,
   alert_cmd, the poweroff and its /proc sampling, and reads
   /run/syswatch/battery and /run/syswatch/cpu; its FIFO gets `alert:`,
   `critical:` and `info:` lines.  Not known yet: whether swbr's FIFO reader
   stays open (syswatch drops a line nobody reads), and whether the user
   wants hibernate (needs resume= and the swapfile's offset on btrfs).
13. LEDs (12-04 12:41): lid-logo dot off -> cfg leds (1.14.517).  Then the
   MANAGEMENT SERVICE question -> 14.
12. umpv (12-04 11:26): /tmp/xdg-n76310/.umpv is u_mpv's, 600 -- the
   user's own umpv cannot use it.  1.14.516: umpv is a launcher of the mpv
   account (media.stack app line); `packagemanager stack services --only
   app-users --run` writes ~/bin/umpv.
11. migrate-scripts (12-04 11:10) put gcc into a vimdiff: BLFS's
   GCC-16.2.0 page vs the LFS gcc script.  Told: answer n (keep yours);
   1.14.515 no longer offers LFS-book scripts.
10. `stack system update` (12-04 09:52): woff2 1.0.2 -> 1.0.3 (svn) and
   openvpn v2.7.9 -> v2.7.10 available; 387 p_* homes vs 62+66 judged --
   answered by 1.14.514 (dep rows, accounting).
9. Backlight (12-04 01:54): n76310 is in `users` + u_*/nimgnu_* only --
   no video, so light's 90-backlight.rules (root:video 664) shuts it out.
   Given: usermod -aG video,audio n76310 now, or 1.14.513's sway-session.
8. gitsync on the new system (12-04 01:45): no ~/.config/gitsync, no
   ~/.ssh/gitsync_ed25519, no known_hosts.  The old system is mounted at
   /mnt/OLD on the new one; path given: make install (1.14.512), then
   LFS_BACKUP_ROOT=/mnt/OLD lfs-backup create --only ssh,git, restore.
7. DONE (12-04 01:27): dev projects fine on the new system; umpv
   installed ("my fail, all good" -- the first mpv reinstall had run
   without it).
   Was: dev projects (12-04): `packagemanager dev` listed six (browser, gitsync,
   swas, swbr, swov, vcam) in a CHROOT shell "on my old system", and "none
   yet" on the booted new system.  Same tree by every other sign (the new
   wifi reached the boot) -- not explained; asked for `ls -l
   /etc/pkgusr/dev-sources.conf /srv/git` on the booted system.  Path
   given: push, create --only dev on the system that has them, restore,
   `packagemanager dev --setup --run`, then update swas/swbr/swov (built
   from url=).  umpv: `packagemanager update mpv --reinstall --run`.
5. Mail: copy the old `~/.claws-mail` into u_claws-mail's home and chown it.
   On the old host claws-mail ran as the main user, so [app:mail] has
   nothing there to take: this one move is by hand (given in the reply).
6. DONE (10:48, setup-system): 8 accounts' Browser data restored; u_browser
   and u_claude "IN USE HERE" (used on the new system), left alone.  The
   archive was made with u_claude and u_youtube running.  The merge took
   the OLD fstab whole (`a`): its `/swapfile ... defaults,pri=1` replaced
   `/swap/swapfile ... noauto` -- fix before the next boot (sed line in the
   reply).  Also taken: the old resolv.conf (dhcpcd rewrites it) and the
   old ifconfig.wlan0 (check IFACE="wlp194s0").
   Was: logins (1.14.505/506): on the host the accounts are
   /home/shared_user/u_* (browser, chatgpt, claude, dokus, gemini, github,
   git, nrwgpt, reddit, youtube have ~/.local/share/wkview) -- and still in
   `install`, the old layout.  Close the browsers, `make install`
   (backup.conf: take the new one, or add the [app:...] sections), then
   `lfs-backup create --run`; on the new system `lfs-backup restore
   <archive> --only logins --run`.  The old host may have u_bard where the
   new one has u_gemini: `--account bard=gemini`.

---

## The tools

    lfs                 the LFS build: interview, chroot, chapters 5-8
    lfs-helper          the in-chroot driver (bash; no Python in the chroot)
    packagemanager      BLFS packages, stacks, accounts, verify
    blfs                turns book pages into install scripts
    lfs-phases          the phase runner every generated script sources
    lfs-kernel          build/install/verify a kernel and its firmware
    lfs-backup          back up backup.conf's files; restore creates what is
                        missing and writes .new beside everything else
                        (replaced lfs-config in 1.14.291)
    lfs-sysvbook        graft the 12.4 SysV flavour onto a systemd-only LFS
                        book -> 13.0-sysv (LFS only; BLFS has no counterpart
                        yet, see deferred).  Its own notes:
                        HANDOFF-sysv-session.md (old; its DRIFT section is
                        history now)

Everything installs with `make install` (default prefix `/usr/bin`; `make
clean` and `make uninstall` exist). `lfs run` refreshes the tools, the stack
files and `kernel.conf` into the chroot; the list of tools comes from the
Makefile's `TOOLS` line, so a new tool needs no second edit.

### Things worth knowing before changing anything

- **Config files under `/etc/pkgusr/` are never overwritten once edited.**
  `make install` records what it shipped in `stacks/.shipped/`; if your copy
  still matches that record it is updated, otherwise the new one lands as
  `.new` and `packagemanager stack <name> --take-new` takes it.
- **`--only <entry>`** runs one stack entry, ignoring the done-cache.
- **`packagemanager reclaim <pkg> --run`** gives a package back files another
  package took from it.
- **`lfs-kernel`** is configured by `/etc/pkgusr/kernel.conf` alone:
  `VERSION` (`latest` asks kernel.org), `ESP`+`KERNEL_NAME` (which decides
  test vs real kernel), `JOBS`, `CONFIG_FROM`, `CONFIG_REFRESH`,
  `FIRMWARE_FROM`/`FIRMWARE_ONLY`, `HEADERS`, `V4L2LOOPBACK`. `lfs-kernel
  list` shows what kernel.org offers; `lfs-kernel verify` checks the result.

---

## Rules this project learned the hard way

These are the ones that cost releases. They are worth applying to new code
without waiting for the failure that proves them again.

**A feature is not proved by a file existing.** ffmpeg and SDL3 installed,
passed `have=`, and had no ALSA, because the library was built after them.
An autodetected feature needs its dependency placed by entry order and a
probe (`expect=`) that reads the built artifact.

**A repair must not be able to fail the thing it is repairing.** It runs
after something already went wrong, so every input it reads may be missing
and every variable it names must be one the caller actually sets.

**Confirm your own effects.** A zero exit is not proof: a phase whose log
says "make: *** Error 1" failed whatever it returned; a write must be read
back (`usermod -d` returned 0 and changed nothing, three times); a step that
installed nothing must not be cached as done; a manifest must exist where
`verify` looks, not merely be written. Five separate bugs, one rule.

**A message that names a thing must be checked against the thing.** Paths,
package names, flags, commands — all machine-checkable, and all were wrong at
some point. The suite now asserts that every flag the failure box suggests is
one the command accepts. If a message contains a path, build it with the code
that builds that path.

**Prose is not code.** A book's example, a NOTE mentioning `cmake`, a shell
diagnostic saying `not: command not found` — five filters and one *injector*
were caught treating text about a command as the command. Anything scanning
generated scripts skips comments unless it has a reason not to.

**Derive lists, never repeat them.** Adding one file meant editing four
places that enumerated files (Makefile, chroot refresh, `.shipped`, the tool
list). When adding something, grep for a sibling's name first: every place it
appears is a place the new thing belongs.

**Two settings must not answer one question.** `pkgusr_home` and
`pkgusr_subdir` could each be read as "where homes live", and two programs
read them differently, so every account had two homes and two tools took
turns correcting each other.

**A package user owns files, not identity.** Ownership, setuid bits, system
accounts and anything on a vfat mount are root's. Do those explicitly, once,
and record what was refused — a silent refusal becomes a mystery hours later
in a different phase.

**Handing over files is for genuine overlap.** A package installing another
package's whole output is duplicating, not overlapping; stop the bundling
(`wrap_mode=nodownload`) rather than transferring ownership one file per
retry round.

**Report what you found, not what you expected.** Four releases went into
guessing linux-firmware's directory layout; one `git ls-files` answered it.
When a tool needs a fact about someone else's data, the first version should
go and read it.

**Say it before it takes a while.** A tool silent for two minutes is
indistinguishable from one that has hung.

**A check must be cheaper and quieter than the thing it checks.** `verify`
was resolving versions over the network and would have created accounts. If
a check needs the network, the accounts and the config to be right, it cannot
tell you whether they are.

**Never record a guess as a fact.** `last-good` named a kernel that had never
booted, because an empty file looked like something to fill in.

---

## 1.14.641 -- your own cgroup tree: job without root

  * appctl: desktop_user (/etc/pkgusr/desktop-user; APPCTL_DESKTOP_USER),
    user_tree: /sys/fs/cgroup/user/<you> with session/ and jobs/,
    controllers enabled below / , user/, <you>/ and jobs/ before the
    handover; the three directories and their cgroup.procs,
    cgroup.threads, cgroup.subtree_control chowned to you (the tree's own
    limits stay root's).  The hook: the desktop user's session from / ->
    user/<you>/session (any PAM service; from anywhere else: untouched);
    an app account's su is moved from / , /apps/* or /user/*/session.
    --apply makes the tree and moves your programs still in / into your
    session (no new login).
  * app-users.sh: the session line in /etc/pam.d/login too (PAM_LOGIN,
    APP_USERS_PAM_LOGIN); --check looks at both.  The suite exports
    APP_USERS_PAM_LOGIN and APPCTL_DESKTOP_USER into $T/sys.
  * job: as root /sys/fs/cgroup/jobs/<name> (/run/job), as a user
    /sys/fs/cgroup/user/<you>/jobs/<name> (/run/user/<uid>/job) -- refused
    with what to do when the tree is missing or this shell runs outside
    it (JOB_SELF_CGROUP for tests).  --no-net: unshare --user
    --map-current-user --net; --own-tmp: --map-root-user for the mount,
    then a nested user namespace maps back to your uid (the command runs
    as you).  --as root's.  The list: root's and every user's (<user>/
    <name>); stop/pause/resume <user>/<name> root's or that user's.  The
    record write: 2>/dev/null around the redirect.
  * isolation: a set started in /user/<u>/jobs/<n> is "job <u>/<n>".
  * README: job as yourself.
  * Suite: one block; the 1.14.637 and 1.14.640 blocks follow (the hook
    rule); app-users, isolation and listing blocks ran alone.

## 1.14.640 -- job: a command in a cgroup of its own

  * stacks/systemtools/job (new, /usr/bin, SOURCES 'file'): `job [<name>]
    [--memory 2G] [--cpu 200%] [--weight N] [--no-net] [--own-tmp] [--as
    <user>] -- <command>` runs it in /sys/fs/cgroup/jobs/<name> (the
    command's name if left out; -2, -3 when taken; cpu memory pids enabled
    below / and jobs/).  The job's subshell enters the group and execs
    [unshare --net / --mount + tmpfs /tmp] [su -s /bin/bash <user> -c] the
    command; job waits outside (INT trapped there, default in the job), so
    the group is removed when it ends -- unless something it started still
    runs (said).  /run/job/<name>: started=, command=.  `job`: the list;
    stop (cgroup.kill) / pause / resume.  Root's (cgroupfs);
    JOB_CGROUP/JOB_RUN for tests.
  * NOT in /sys/fs/cgroup/builds, though swbr's builds cell would show it
    there: packagemanager's "building now" and `lfs-helper builds
    --pause` take every directory there for a package build.
  * appctl's su hook moves only from / or /apps/* (was: not from
    /builds/*): a `job --as u_<app>` stays in its job.
  * isolation: a namespace set started in /jobs/<name> is "job <name>".
  * README: a paragraph with examples.
  * Suite: one block; the 1.14.637 block follows (the hook's rule); the
    listing and isolation blocks ran alone.

## 1.14.639 -- the tools listing names what a step installs

  * stacks/systemtools/systemtools step_tools: a script shipped directly in
    /etc/pkgusr/stacks/ (not .stack/.sh/.conf/.new/.bak/.prev) with its
    "# <name> --" line is listed among the tools (described from the
    shipped copy, [not installed] when /usr/bin lacks it); the step that
    installs it is the stacks/*.sh naming "/<name>}" or "/<name>"" --
    app-users for appctl and app-sandbox.  A changed copy names its step
    under "changed since installed"; `<prefix>_tools appctl` shows the
    usage, and the step when it is not installed yet.  appctl stays the
    app-users step's, root's (root runs it on every su).
  * Suite: one block; the 1.14.595 and 1.14.636 listing blocks ran alone.

## 1.14.638 -- a README section on the tools' own man pages

  * Makefile MANSECT: a line `<!-- man: <tool> ... -->` above a README
    heading puts that section (to the next heading of its level) on those
    tools' pages, between DESCRIPTION and SEE ALSO, as a .SH of its own;
    MD2MAN skips the marker line, so lfs-pkgusr(7) does not show it.
    `info <tool>` shows the man page, so it is there too.
  * README: "Add a package or an account" marked for packagemanager and
    usermanager; its app row says where Application users is.
  * Suite: one block (make man); the 1.14.562/563/564 man blocks ran alone.

## 1.14.637 -- each application account in a cgroup of its own (appctl); the stack list's updates

  * stacks/appctl (new; the app-users step installs it to /usr/bin):
    - the su session hook: /etc/pam.d/su gets `session optional pam_exec.so
      quiet seteuid /usr/bin/appctl` (backup, before "# End"); with
      PAM_TYPE=open_session and an account in /etc/pkgusr/app-cgroups (root's,
      644) it moves $PPID (su) into /sys/fs/cgroup/apps/<account> -- never a
      su inside /builds/*, never an account not listed; always exit 0.
    - --apply (the step): cpu memory pids enabled below / and apps/, the
      groups made, memory.max / cpu.max set ("max" without a limit), an
      empty group of a gone account removed.
    - typed: the list (programs, memory, CPU, limits, running/paused);
      stop (cgroup.kill), pause / resume (cgroup.freeze); as the desktop
      user through user-service ("apps" in user-service.conf).
  * app lines: memory=<size> (memory.max) and cpu=<N>% (cpu.max), checked
    in _app_entry_check and app-users.sh; _app_line's tail carries them
    (fields 13, 14); per account the first line that names one counts.
  * app-users.sh 2c: installs appctl, writes /etc/pkgusr/app-cgroups
    ("prefix u_", one line per account; APP_USERS_ONLY keeps the others'),
    the su session line, appctl --apply.  --check: appctl the one beside,
    the list there, the session line in /etc/pam.d/su.
  * THE SUITE NEVER REACHES THE MACHINE'S APP-USERS FILES: it exports
    APP_USERS_SANDBOX_DST, APP_USERS_APPCTL_DST, APP_USERS_CGROUP_LIST,
    APP_USERS_PAM_SU, APPCTL_CGROUP, APPCTL_LIST into $T/sys (blocks ran
    app-users.sh whole with the real /usr/bin, /etc/pkgusr and, where they
    set no APP_USERS_PAM_SU, the real /etc/pam.d/su).
  * packagemanager _list_stacks: UPDATES by _own_book_nv + _pkg_state
    ("update available" only), as --status -- it counted every difference
    against the default book, newer ones too (linux-pam 1.7.4 vs 1.7.2,
    media's svn builds).
  * _pkg_file_list: pkg.lst, else lfs-helper's manifests/<name>.files (as
    is_installed reads) -- _pkg_programs, --status --full's WHAT IT
    INSTALLED and info's file count read only pkg.lst ("-" for mpv ...).
  * _pkg_state: a package a git entry built (its script's is_git=1) is
    "from git" with its git_ref -- not judged against the book's page.
  * README (memory=, cpu=, appctl), apps.stack's app-line notes,
    usermanager --help.
  * _book_view uses _own_book_nv (the duplicate-code check); lfs-helper's
    1.14.631 meson repair braces ${kre}/${val} (shellcheck SC1087 -- that
    release ran its blocks only, so the cleanup block never saw it).
  * Suite: one block; the 1.14.501 --check block follows (appctl, list,
    session line); the app-users, info, stack update/status and
    user-service blocks ran alone.

## 1.14.636 -- one judgement for stack update and --status; the tools as they read; Ctrl+C

  * packagemanager _own_book_nv (out of _book_view): a dependency's own
    book.  --status judged every dependency against the walk's version --
    the svn page, because the walk reads the entries' from-book -- while
    the stack's rule (media.stack) is "Dependencies OUTSIDE this file stay
    on the default book", and update judged them so: "behind: 84" beside
    "1 update".  Now both: an entry against the walk, a dependency against
    _own_book_nv, through _pkg_state (the LFS book for LFS-built ones).
  * stack update: "not built yet" = _stack_pkg_counts' todo (what a run
    builds), named; the 30 were recommended by packages there before the
    stack.  --status --full: those are "skipped", with a footnote.  The
    walk's "<entry>: read from <book>" notes are quiet (_QUIET_BOOK_NOTES).
  * The stack listing: "add your own: /etc/pkgusr/stacks/<name>.stack".
    README: "Add a package or an account" (a stack of your own: book, git,
    tar, app lines, the options, the commands).
  * late-deps: the unmatched names in one line; the why with --verbose.
  * Ctrl+C: _interrupted/_excepthook in packagemanager, lfs, usermanager,
    blfs, lfs-sysvbook (1.0.4): a KeyboardInterrupt not caught by main
    (while loading, or a second one during the cleanup or the threads'
    join at exit) is one line and exit 130 (os._exit).  The 0.2 s while
    Python compiles packagemanager is before any of its code runs.
  * systemtools: syswatch typed shows /run/syswatch (service_pid, show);
    --foreground runs the watcher, refused beside the service (two would
    both act on the battery).  microphone and webcam are /usr/bin's (they
    ask user-service; /usr/sbin is root's PATH only); user-service.conf
    follows; the old copies go (installed.lst).  Descriptions of lid,
    microphone, webcam, wifi, zzz, syswatch; the tools command listed
    last.
  * isolation: the cgroup from /proc/<pid>/cgroup (ps leaves 0::/ out --
    the root group showed 0); whole names (comm is cut at 15; by name too);
    accounts once (root,+1); a set started in /builds/<acct> is "build
    <acct>"; security modules from dmesg without securityfs; the usual
    sysctl values beside weak ones, and in --help.
  * Removed bubblewrap-1.2.0.zip from the source tree (a PyPI download of
    Dec 16 that shipped since).
  * Suite: blocks for the stack judgement, the tools, Ctrl+C; the 1.14.514,
    1.14.595, 1.14.629 and late-deps blocks follow (all run alone).

## 1.14.635 -- isolation: the cgroups and namespaces in use

  * stacks/systemtools/isolation (new, /usr/bin, SOURCES 'file'):
    `cgroups` (populated groups: processes, memory.current, cpu.stat
    usage, limits that are not the defaults, FROZEN, programs);
    `namespaces` (one ps -eo ...ns...,cgroup,comm; the reference is pid
    1's, else the most common per kind; sets by the namespaces that differ,
    the starter = oldest member whose parent is outside, "in #k" for the
    set its parent is in; bwrap with --ro-bind / / and --tmpfs /dev/shm is
    named app-sandbox; unreadable programs counted); `<pid|name>` (NSpid,
    cgroup, own/shared kinds and who made them, seccomp, no_new_privs,
    capabilities -- "all but ..." when most); `kernel` (cgroup v2/v1,
    user namespaces, app-sandbox, seccomp, LSMs, yama, /proc hidepid,
    kptr/dmesg_restrict, BPF, protected_*).  ISOLATION_CGROUP and
    ISOLATION_PS for tests.
  * README: a paragraph under Application users.
  * Suite: one block (fake cgroup tree, fake ps; run alone with the
    systemtools listing block).

## 1.14.634 -- info's built row; the sandbox brings in the player's directory

  * packagemanager print_package_info: the built row applied .lstrip to
    the format's tuple (a crash on every installed package with a build
    time).  The 1.14.497 info test now gives libreoffice and bash a
    pkg.lst (and libreoffice a .stack-entry), so built/programs are run.
  * app-sandbox player_dir: mpv-extended's push socket is
    /tmp/mpv-extended-<user>/queue.sock, the directory 0711 in its user's
    own group -- not one of the account's groups, so shared_tmp left it
    out and every push from browser-mini said "<user> has no player
    running".  Bound read-only when it is a real directory owned by
    $MPVX_USER (checked outside: inside, other users are "nobody").  The
    header no longer says the player is in the runtime dir.
  * app-users.sh --check: the installed app-sandbox must equal the one
    beside the script -- a new one was never installed (check passed,
    step skipped).
  * NOT fixed here: mpv-extended's client checks the socket's owner by
    SO_PEERCRED; in bwrap's user namespace (bwrap is not setuid; upstream
    dropped setuid in 0.13.0 after CVE-2026-41163) the player's uid shows
    as the overflow uid 65534, so it refuses ("... is not owned by
    n76310, refusing").  Proposed for mpv-extended: accept the overflow
    uid only when the socket's directory is a mount root
    (STATX_ATTR_MOUNT_ROOT) -- bound by whoever built the namespace.
  * Suite: one new block; the 1.14.501 --check and 1.14.497 info blocks
    follow (all run alone).

## 1.14.633 -- info: what a package is, built when and by what, its dependencies' state

  * packagemanager _about_for: the page's own "The <X> package/library/
    module contains|provides|is ..." sentence; else _lfs_description (the
    LFS book the system was built from: "The Shadow package contains
    programs for handling passwords in a secure way."); else the first
    paragraph.  import html.
  * print_package_info: account as one statement ("p_shadow (uid 10049):
    129 files in /usr/src/pkgusr/p_shadow"); `built` (date, and the stack
    entry from .stack-entry, or "the LFS build"); `programs` (pkg.lst's
    bin/sbin); required/recommended/optional each "(installed)" or
    "(not installed)".
  * Suite: the 1.14.497 expectations follow; a 1.14.633 block (both run
    alone).

## 1.14.632 -- the optional-features note only when a run made something late

  * packagemanager _late_since(t0): the packages first installed since
    the run began (_first_installed >= t0) -- none: nothing read, nothing
    said; else the packages built before them that list one as
    recommended/optional (docs and build tools not counted).  The stack
    run names them (10 at most) and `late-deps --rebuild --run`; the
    fixed two-line note is gone.
  * Suite: a 1.14.632 block (run alone).

## 1.14.631 -- pulsemixer; a meson option the build names is set where it is

  * sway.stack: git pulsemixer (GeorgeFilipkin/pulsemixer, ref=latest,
    the script installed as /usr/bin/pulsemixer) instead of book
    pavucontrol (gtkmm-4's C++ chain).  README.
  * lfs-helper _meson_opt_from_log: a key the script sets already
    (-D key=..., -Dkey=..., quoted) gets the build's value there; only a
    key it does not set is inserted after `meson setup` (machine.conf's
    rule).  Not again when the value is there already.
  * Suite: the 1.14.625 check follows; a 1.14.631 block (related blocks
    run, not the whole suite: "dont run the full suite if not required").

## 1.14.630 -- wifi: numbered network files, the name inside

  * wifi: networks are WIFI_DIR/wifi_NNNN; the name is the ssid= line
    ("quoted", hex for a " or \ or a control character).  is_net_file (one
    network block, not wpa_supplicant*), ssid_of, ssid_line, net_files,
    net_next, net_find (name, number, wifi_NNNN -- never a path),
    wifi_renumber (files named after their network get a number, chmod
    600; a copy of a numbered file goes; a differing one is kept and said).
    list/connect/new/remove ask for root and renumber; remove needs no
    card.  new: the name asked when not given (any name), the key from
    wpa_passphrase's psk= only.  list: number, name, kind.  net_file gone
    (`wifi remove ../../etc/passwd` had been a path, as root).
  * user-service.conf: wifi takes list too.  README: wifi.
  * Suite: the wifi fixtures numbered; the wpa_passphrase stub gives 64
    hex; a 1.14.630 block.  (A fixture edit duplicated half the suite
    file -- it searched for the runner's own "#@@ SUMMARY @@"; repaired,
    checked against the 1.14.629 copy.)  973 PASS.

## 1.14.629 -- user-service: root for the desktop user's tools; audio

  * stacks/systemtools/user-service.c: setuid root (4750 root:<user>).
    `user-service` lists; `user-service <action> <args>` runs the listed
    script as root.  The caller must be /etc/pkgusr/desktop-user (or root);
    the lists (/etc/pkgusr/user-service.conf, .local) and every directory
    above them root's alone, else not read; the action listed, its first
    argument allowed; arguments of [A-Za-z0-9 ._%:+=@,-] and UTF-8 (no /,
    no shell characters, not "." or ".." -- wifi names a file after the
    network, cursor writes a sourced file), at most 32 of 512; the script
    a regular file only its owner can change, owned by root or an `owner`
    of the list, never the caller, in root-only (or sticky) directories;
    setgroups/setgid/setuid 0, clearenv (PATH, HOME, USER_SERVICE_CALLER,
    TERM/LANG/LC_ALL/COLORTERM/NO_COLOR if strict), umask 022, cwd /,
    fds >2 closed, syslog authpriv (caller, action, first argument), execv.
  * install_systemtools: kind `cc` (a C file beside it); the entry.
    systemtools.sh: SUID_FILES (seatd-<user>, user-service) moved aside,
    put back, 4750 root:<user>; writes /etc/pkgusr/user-service.conf from
    the shipped list plus `owner p_<user>`; desktop-user root:root 644.
    base.stack expects both setuid and the list.
  * microphone (enable/disable/reroute), webcam (enable/disable/start/
    stop), wifi (need_root): as_root execs user-service.  cursor: the root
    part through user-service, no password; --system validates theme and
    size and hands the setting to USER_SERVICE_CALLER.
  * audio-service is `audio` (`audio [start]`, stop, status); sway-session
    removes its old audio-start/audio-service and moves `exec` lines.
  * systemtools listing reads cc entries.  README: user-service, audio.
  * Suite: the 1.14.102/620/627 checks follow; a C source says what it is
    in " * name.c -- "; a 1.14.629 block builds user-service with its own
    paths and tries it setuid as nobody.  972 PASS.

## 1.14.628 -- microphone test draws its level bar with a sound server

  * microphone test: PIPEWIRE_NODE=<source> arecord -D pipewire ... -vv
    (the "###" bar), aplay -D pipewire; the file in the runtime dir (a
    root-owned /tmp/test-mic.wav was not the user's to overwrite), removed.
  * Suite: a 1.14.628 block.  971 PASS.

## 1.14.627 -- audio-service; a linked mic card without UCM

  * audio-start is audio-service everywhere (lfs, README, sway-session,
    app-users, sway.stack expect=, microphone, suite).  sway-session
    removes its old /usr/bin/audio-start and turns `exec audio-start` in
    the desktop user's sway config into `exec audio-service` (file kept).
    Logs: $XDG_RUNTIME_DIR/audio-service/.
  * microphone: ucm_linked (spa-acp-tool -c N info says "File exists"),
    wp_no_ucm (root: /etc/wireplumber/wireplumber.conf.d/
    51-mic-without-ucm.conf, device.name from udev ID_PATH and
    api.alsa.card.name, api.alsa.use-ucm = false), restart_wp (wireplumber
    again with its own environment, as the session user); only when the
    server has no source on the mic card.  card_why_not names it.
  * Suite: a 1.14.627 block.  970 PASS.

## 1.14.626 -- the man index outlives the build; the sound servers keep logs

  * lfs-helper _cg_detach: a (sub)shell into $CG_ROOT/background; pm-install
    starts mandb from there, so the build's cgroup no longer kills it.
  * audio-start: each server's output in $XDG_RUNTIME_DIR/audio-start/
    <name>.log (new at each start); status names the directory.
  * microphone wp_says: with no reason of its own, wireplumber's lines
    about the card from that log, and `spa-acp-tool -c N info`.
  * Suite: a 1.14.626 block.  969 PASS.

## 1.14.625 -- what a stack entry installed; pavucontrol; why the mic card is left out

  * packagemanager: a stack run sets PM_STACK_ENTRY (stack file, kind,
    name); lfs-helper pm-install writes it to the package home as
    .stack-entry.  which-package names the entry and the command to run it
    again; `stack <name> --status --full` has an entry table (KIND, ENTRY,
    STATE, WHAT IT INSTALLED: the programs of its package users' pkg.lst,
    or a cfg step's script).  The "once --status" hint only outside
    --status, and only for stacks with book entries.
  * sway.stack: book pavucontrol after wireplumber.
  * microphone card_why_not, when the server has no card for the mic: a
    PCM held open (/proc/asound owner_pid), device files the session user
    cannot open, udev's SOUND_INITIALIZED missing; udev_announce (root)
    triggers a change event for that card and waits again.
  * README: which-package, --status --full, pavucontrol.
  * Suite: a 1.14.625 block.  968 PASS.

## 1.14.624 -- the kernel's directory by its boot entry; the mic card's profile

  * lfs-kernel _esp_dir_spec: the root a directory's kernel boots, from
    refind_linux.conf or else a refind.conf menuentry loading from it;
    _esp_dir_is_ours and _esp_dir_whose use it.
  * lfs-kernel: the ESP decision moved below the helpers; booted natively,
    a kernel.local whose directory boots another system is set aside for
    kernel.conf's (when that one is this system's), with a warning and
    `rm kernel.local`.  New `lfs-kernel whose [<dir>]`, reads only.
  * lfs-helper health: the kernel line from `lfs-kernel whose`, plus a
    line for a kernel.local set aside; the old check stays as fallback.
  * microphone: mic_on_card finds the server's source or card by card
    number, sysfs path or device; a card without a source gets its best
    input profile (set-card-profile); the failure shows the card's
    profiles, or the server's cards when it has none for the mic.
  * Suite: the ESP tests load _esp_dir_spec; health stubs lfs-kernel;
    the 1.14.621 message; a 1.14.624 block.  967 PASS.

## 1.14.623 -- ~/bin first for every login; health checks the launchers

  * install_shell_startup_files: /etc/profile.d/zz-home-bin.sh prepends
    ~/bin (the skeleton ~/.bash_profile never put it in PATH).  base.stack
    shell-env expects it, so existing systems get it from a stack run.
  * lfs-helper _launchers_reached, in health: the launchers in ~/bin
    against the session's PATH (the user's sway or bash, /proc environ),
    or, with no session, the dirs the user's dotfiles prepend; says when
    ~/bin is missing, and which launchers an earlier dir hides.
  * README: ~/bin comes first from profile.d; your scripts elsewhere.
  * Suite: a 1.14.623 block.  966 PASS.

## 1.14.622 -- mirror on workspace 10; ~/.config made as the user

  * mirror: the window goes to workspace number MIRROR_WORKSPACE (10),
    that workspace onto <to>, full screen, shown; the focus back.  Empty
    MIRROR_WORKSPACE: as before.  The message names the workspace.
  * sway-session: ~/.config and ~/.config/sway made with install -d as the
    desktop user; a root-owned ~/.config in a home the user owns is given
    back (the directory alone).
  * Suite: the 1.14.588 mirror message; a 1.14.622 block.  965 PASS.

## 1.14.621 -- microphone: the session's server from root; enable sets the default

  * find_session/as_session: as root, pactl and pw-record/pw-play run as
    the desktop user, in the runtime dir its pipewire-pulse runs in (from
    /proc/<pid>/environ); runuser where it exists, else shadow's su.
  * mic_source also matches api.alsa.card / api.alsa.pcm.card and the
    card's device (acp_pdm_mach.0) in the node name; wait_source waits up
    to MIC_WAIT (10) s for a card loaded after the server started.
  * enable: with a server, ends with the mic as its default source.  A
    missing source lists what the server has, and the restart that helps.
  * pa(): libpulse's cookie message filtered.
  * Suite: microphone blocks hermetic against a live session; a 1.14.621
    block.  964 PASS.

## 1.14.620 -- a failed systemtools build keeps the seat wrapper

  * systemtools.sh: the root-owned wrapper is moved to seatd-<user>.prev,
    not removed; keep_old puts it back when pm-install fails or installs
    no wrapper, and a good build removes .prev.
  * base.stack: cfg systemtools expect='test -u /usr/bin/seatd-<user>', so
    a missing wrapper makes the step fail and a stack run rebuilds it.
  * Suite: the 1.14.102 checks look for the move aside; a 1.14.620 block.
    963 PASS.

## 1.14.619 -- one sound server for every account; zzz says why no resume

  * sway-session alsa_default_for: AUDIO=pipewire|pulse links pipewire's
    50-pipewire.conf / 99-pipewire-default.conf into /etc/alsa/conf.d and
    turns pcm.!default / ctl.!default of /etc/asound.conf and ~/.asoundrc
    into marked comments (.bak kept); AUDIO=alsa gives them back.
  * microphone: with a server (pactl reaches one) default / volume / test /
    status use the server's source on the ACP card; config leaves out the
    ALSA default; as root it says the server is not reached.
  * zzz: the rEFInd check warns only when the default selects a menuentry
    whose root= is not this system's ("NimGnu from" is right); hib_why_not
    compares resume_offset= with btrfs map-swapfile; status shows the last
    hibernations from the logs, "no 'back'", and boot.log's "software
    suspend data detected".  syswatch logs "back (hibernate)".
  * Suite: the zzz and microphone blocks hermetic (no real swaps, logs,
    ESP or server); a 1.14.619 block.  962 PASS.

## 1.14.618 -- zzz: the next power-on must boot the system that hibernated

  * zzz boot_back_why_not: refind.conf (ZZZ_REFIND_CONF, else on the ESP)
    without `default_selection +` -> `zzz status` warns, and every
    hibernation (the critical battery's too) says so and logs it.  Not
    refused: at 1 % an image is better than none.
  * README Power: one system's hibernation and the other's boot do not mix.
  * Suite: the power block checks both cases.  961 PASS.

## 1.14.617 -- the main user's home is closed to the application accounts

  * usermanager _private_main_home, step 0b of every account's setup (so
    `cfg app-users`, which re-applies them all, fixes a running system):
    `chmod o-rwx` on the main user's home and on each directory of HIS a
    link in it points to outside it (~/Data -> /data).  Not the hub
    (/home/Shared), not a directory someone else owns; group bits and ACL
    entries untouched (a dev source's named entry keeps working).
  * lfs-helper init-accounts: the same on the home useradd just made.
  * Suite: one block.  961 PASS.

## 1.14.616 -- microphone: intmic found from the config files

  * has_intmic greps /etc/asound.conf, ~/.asoundrc, /etc/alsa/conf.d
    (MIC_ALSA_CONF overrides) instead of `arecord -L`, which lists only
    devices with a hint; `config` gives intmic a hint, so it is listed too.
  * Suite: the microphone block no longer fakes `arecord -L`.  960 PASS.

## 1.14.615 -- microphone: the test goes through the slider

  * systemtools/microphone: `test` records through "intmic" when that
    device is defined (arecord -L), plughw: otherwise (and says so);
    `volume [N%]` shows or sets the "Internal Mic" slider (made on first
    open, stored with alsactl); `config` prints the ALSA lines (dsnoop +
    softvol -10..+30 dB + capture default) for /etc/asound.conf; status
    shows the slider.  The header says why the gain is software.
  * Suite: one block.  960 PASS.

## 1.14.614 -- lfs-backup 1.3.26: create refuses while an app account runs

  * running_apps_check, before anything is copied (it was a warning after
    the copy, under a page of rows): an application account with a process
    -> its data would be copied mid-write (cookies.sqlite and its -wal a
    moment apart: a login lost).  A dry run says so; `create --run` stops
    with the accounts named and `pkill -u <account>`; `--running-ok` copies
    them anyway.  Only on the running system, only when the config has an
    [app:] section.
  * Suite: one block.  959 PASS.

## 1.14.613 -- the first boot: logs root's, errors says nothing failed

  * services.stack `cfg logs` (stacks/logs.sh): every file /etc/syslog.conf
    names 0640 root:root, made empty when the first boot has not made it
    yet.  syslogd made them 0644 -- auth.log (every su and login) readable
    by every account.  syslogd keeps the mode of a file that is there, and
    nothing rotates them.  --check: none readable by others.
  * `packagemanager errors` after a clean setup-system: "Nothing has failed:
    no stack entry is failing, and no install/update run is recorded yet."
  * Not changed, waiting for the user's answer: the YouTube login (archive
    made with u_youtube running?  step 8 "IN USE HERE"?).
  * Suite: one block.  958 PASS (the new sandbox needed the LFS book in
    /usr/share/lfs/books for the book's own checks).

## 1.14.612 -- before the next full run: git sources survive a cut connection

  * A GIT SOURCE HAD ONE TRY.  Tarballs get three rounds over every mirror,
    lfs-kernel's clones four tries (1.14.606); a stack's git entry --
    clone, fetch, submodules -- had one, and one reset connection stops a
    stack run hours in.  lfs-phases' _pp_git_net: four tries, 15 s apart
    and doubling (FETCH_TRIES / FETCH_RETRY_WAIT in the environment), a
    half clone cleared between them.  A refusal (no such repository, a
    password wanted) and a local path are not the network: one try, and
    the clone's own explanation as before.
  * systemtools' two downloads (sway_start, seatd-user) and its git kind
    get the same rule (_net).
  * CHECKED, NOTHING TO CHANGE: usermanager reaches the tree (the TOOLS
    line make install writes, sync-tools reads); no caller of the removed
    `packagemanager user` is left; `--help` of all 139 subcommands of
    lfs, packagemanager, usermanager and blfs parses; set-book takes the
    self-made 13.1-sysv book; the LFS sources (retries, mirrors, IPv4
    fallback) and the svn book (a failed refresh reads the cached one)
    were already safe.
  * Suite: "a git source or download the network cut off is fetched
    again; a refusal is not".  957 PASS.

## 1.14.611 -- duplicated code, merged

  * HOW IT WAS FOUND: every Python function hashed (as written, and with
    names and constants blanked), every shell function hashed, and every
    run of 5+ code lines compared within and across the tools.
  * WITHIN A TOOL, ONE COPY.
    - packagemanager: cmd_script_status carried verify's closing block,
      dead (its states never occur there) -- gone; install and update
      share _plan_reason, `links` one _print_link_tree, the two restamps
      one _write_stamped, info and list one _stack_source_entries, `stack`
      and `update --stack` one _use_stack_books; the missing-tools warning
      reads _build_tools_used instead of a second scan.
    - lfs: set-default and build-system set-book (twice: the set-default
      alias was its own function) share _book_must_exist -- set-book now
      gets the full check (did you mean, offline); the two prefixes one
      _account_prefix; the two snapshot commands one _snapshot_cmd; the
      two ownership loops one _build_dirs_not_owned.
    - blfs: one _stream_to for both downloads; deps, rdeps and order find
      a package with _anchor_or_exit -- rdeps skipped resolve_anchor, so
      `blfs rdeps mako` failed where `deps mako` worked.
    - usermanager: create and setup take one option list (_account_args).
    - lfs-helper: snapshot and snapshot_dirs one _snap_find; the three
      hand-overs in share_new_dir_with_tree_owner one _give_dir_to_group;
      grant_dir_access ran chgrp/chmod twice (once silently) and wrote the
      map with its own copy of _record_collector_dir; the setid recorder is
      written into the install and chmod wrappers from one place (the
      wrappers it writes are byte for byte the same).
    - lfs-backup: restore and the .new merge read the plan with one
      plan_target.  lfs-kernel: set and del rewrite kernel.conf with one
      _conf_rewrite -- a set now also drops a later assignment of the same
      key, which, sourced, would have won over the value just set.
  * ACROSS TOOLS each stays one file, so a copy is kept -- word for word:
    _build_id, _build_leftovers, _stop_build_leftovers, _print_table,
    _fn_body and _dev_nodes_broken (lfs's had drifted in wording), the
    table awk of lfs-kernel and lfs-backup, and usermanager's copies.
  * LEFT ON PURPOSE: the stack scripts' one-line note()/warn() (each runs
    alone), argparse options install and update both take, the tar and cp
    wrappers' five-line stderr capture (separate generated scripts).
  * Suite: block "one copy of each piece of code" -- the shared helpers
    one text, no two functions with one body, no run of 6 shell / 7
    Python code lines twice in a tool.  Wrappers in tests come from
    make_wrappers (_wrapper) instead of being cut out of the source: one
    test had been skipping itself silently since the cut stopped matching.

## 1.14.610 -- every script clean before a full build

  * pyflakes over the seven Python tools: clean but for the two readline
    imports (line editing, on purpose).  shellcheck -S error over every
    shell tool: clean.  Warnings read one by one; what is left is on
    purpose (literal ~ in lfs-backup, case globs, locals of one name in
    several functions).
  * ONE STACK DIRECTORY.  Six readers of a STACK_DIR that was never
    defined (behind a globals() guard), two of PM_STACK_DIR, seven of the
    bare path.  `_installed_stacks_dir()` says it once; PM_STACK_DIR moves
    it, as the stack files' own checks already assumed.  cmd_stack and
    _setid_table use `_stack_dirs()`.
  * THE FAILURE REPORT CUT PERL MAN PAGES AT THE FIRST COLON.  The
    colon-aware match (XML::Parser.3) sat on a list nothing read; the one
    reported still cut the name.  Moved over, a compiler's ":12:3" dropped,
    the dead list gone, the log tail only.
  * A COMMAND IN A MESSAGE.  app-users.sh said "so `su - u_<name>` will keep
    asking" in double quotes: bash ran the backticks.  Quoted plainly now.
  * Three `# shellcheck disable=SC… -- reason` directives disabled nothing
    (the reason needs `#`).  Fixed in lfs-backup and sway-session.sh.
  * RETIRED: lfs-helper's u_/nimgnu_ installers from packagemanager_install
    (_pm_install_app_user, _pm_install_collector_dirs, _pm_check_groups and
    four helpers; 217 lines).  They read install_groups=/nimgnu_groups_dir
    lines nothing writes any more, hard-coded one system's prefix and
    n76310, and duplicated what usermanager does.
  * Dead code: a first _book_label overridden further down, unused imports
    (usermanager, lfs, packagemanager), unused locals (a _required_graph
    and a Tarjan map computed and dropped, a VERSION "# from:" read and
    ignored, seen_anchors twice in blfs), f-strings with no fields, LEGACY
    and MAIN_HOME in two stack scripts, trailing blanks.
  * Suite: the pyflakes check has no STACK_DIR exception and reads
    usermanager; the system.stack check sets PM_STACK_DIR.  955 PASS.

## 1.14.609 -- usermanager: the application accounts, split out of packagemanager

  * HOW IT WAS CUT: an ast walk from the ten cmd_user_* entry points (names
    a function assigns itself are not references -- `main` the desktop user
    is not main()).  117 names / 2 400 lines; what the package side still
    reaches stays in packagemanager too.  58 definitions MOVED (1 720 lines:
    launchers, the template, desktop entries, icons, app homes, the hub,
    access kinds, PAM, purge/delete, ...), 53 COPIED (config, messages,
    _run, _user_exists, collector-group helpers, _launcher_hides, ...).
    usermanager is GENERATED from packagemanager's own source -- each node
    with the comment block directly above it, in source order -- plus its
    own header, parser (the old `user` subparsers with usub = top level)
    and main.  pyflakes: no undefined name in either (STACK_DIR in
    packagemanager was flagged before, guarded by a globals() test).
  * THE STACKS STAY packagemanager's: `user app-lines` is now the stack
    verb `packagemanager stack app-lines [--account|--existing|--names]`
    (cmd_stack_app_lines).  usermanager's _write_renamed_launchers needed
    the stacks' app entries: its _app_entries_all runs `packagemanager
    stack app-lines` (beside it, else PATH) and splits the " | " lines --
    the same contract app-users.sh reads; a line without " | " (a note on
    stdout: the book-mismatch warning here) is skipped; "-" is unset, an
    icon of "-" is kept ("no icon").  usermanager carries no stack parser.
  * No forward: `packagemanager user` is gone (help: "(application users)
    their own tool now: usermanager --help").  app-users.sh: UM =
    APP_USERS_UM / usermanager for setup, create, launcher, remove-launcher;
    $PM stack app-lines.  Every "packagemanager user X" in lfs-helper, lfs,
    README, apps.stack, skel-u_xdg/.bash_profile and the moved code says
    "usermanager X".
  * A seventh tool: Makefile TOOLS (bin, man page from --help, the chroot's
    tools list, tool-stamps), lfs _OUR_TOOLS and _TOOLS_FALLBACK,
    packagemanager's _OUR_TOOLS (a copy: both), the completion (registered,
    linked on install, removed on uninstall; `user` gone from its nested
    commands), README's tool table.  Version: TOOL_VERSION in usermanager
    too -- the bump seds `packagemanager usermanager`, and its marker.
  * Tests: 23 blocks read the moved code from packagemanager.  By rule:
    _slice_def / sed '/^def X/' of a moved X -> "$um_src"; a grep whose
    pattern packagemanager no longer has and usermanager has (checked with
    grep itself) -> "$um_src"; a Python block that calls only moved names
    -> usermanager; four that need both load both (pm and um).  Blocks
    wholly about accounts: their pmt -> "$um_src".  app-users.sh runs keep
    their stub packagemanager: _au_um makes a usermanager that hands its
    words on as `user ...`, _au_pm asks `stack app-lines` as `user
    app-lines`.  New block: help/version, no user command left, the 53
    copies IDENTICAL (ast, source text), app-lines parsed from a stub,
    app-users.sh, TOOLS/completion/lfs, no "packagemanager user" anywhere.

## 1.14.608 -- one table layout for the lists

  * As packagemanager's _print_table (stack show): columns as wide as
    their content, an UPPERCASE header (dim on a terminal), two spaces,
    the last column unpadded.
  * lfs-kernel _table (awk, TAB rows, header first, C_D/C_0): `list` KIND
    VERSION; `config list` CONFIG KERNEL SAVED; `enable --list` NAME STATE
    WHAT, STATE "enabled" when the row's CONFIG_SET_<ROW> is set.
  * lfs-backup row/rows_print (ROWS array): `list` and `create` collect
    SECTION PATH NOTE and print one table at the end (create's lines came
    while it copied).  PATH before NOTE: the tests read "path  *note".
    u_add's last argument is a TAB row now.  lfs-backup 1.3.23.
  * lfs and blfs: a copy of _print_table (separate scripts).  lfs books:
    BOOK WGET-LIST USE; the site's list BOOK INIT STATE; snapshot list:
    NAME SIZE TAKEN NOTE (note; progress; toolchain).  blfs books: BOOK
    VERSION FETCHED USE FILE (no [brackets]); available: BOOK VERSION
    INIT USE.  Store:/Default: lines unchanged (packagemanager reads them).
  * packagemanager books: one table per store, BOOK SIZE STATE; "not
    used" yellow, "not cached" red (_STATE_COLOR), the fetch hint under
    the table.  _book_in_use("blfs") took the first [bracketed] file --
    alphabetical, the bug _current_blfs_book had fixed -- now the default.
  * Not a table, left: `lfs build-system list` is a checklist ([ ] step).

## 1.14.607 -- a perl module's install: the right directory, no perllocal

  * unwritable_dirs_from_log took every absolute path on a permission
    line.  Perl's "mkdir .../site_perl/File: Permission denied at
    .../core_perl/ExtUtils/Install.pm line 470." gave core_perl/ExtUtils
    (the module that SAID it): the repair made it group-writable to
    nimgnu_perl, permanently, and site_perl only came along because the
    same group shares it.  The _tail now drops " at /<file> line <n>."
    (sed).  Reproduced with the old slice: both dirs; now site_perl only.
  * lfs-phases _pp_layout (every pkgusr_run): PERL_MM_OPT gets
    NO_PERLLOCAL=1 (kept if set; a script's own options kept).  Every
    MakeMaker module appended to core_perl/perllocal.pod, owned by the
    first: each later one ended in "WARN a shared registry file could not
    be updated".  Tried here (EU::MM 7.70): perllocal 1 -> 0, the module
    installed.  The shared-registry handling stays for other families.
  * _package_already_owns_files counted `find <install dir> -user acct`
    -- /usr/src/pkgusr/<acct> is under /usr, so the unpacked source
    counted: "already owns 74 file(s)" for a module of three, and a build
    that installed NOTHING passed as "a re-run over its own work".  The
    account's home is pruned.
  * On the machine (the run's tree), once, the wrong grant:
      chgrp p_perl /usr/lib/perl5/5.44/core_perl/ExtUtils
      chmod g-w   /usr/lib/perl5/5.44/core_perl/ExtUtils
      sed -i '\#^/usr/lib/perl5/5.44/core_perl/ExtUtils|#d' \
          /usr/src/lfs-pkgusr/groups/collector-map

## 1.14.606 -- a cut firmware fetch is tried again, and named

  * lfs-kernel _net_try <what> <dir to clear or ""> <command as $acct>:
    FETCH_TRIES (4) attempts, FETCH_RETRY_WAIT (15 s, doubling: 15, 30,
    60), a broken clone's directory removed between tries; after the last
    FETCH_WHY = "<what> failed N times (git's error above) -- a cut
    connection, most likely; nothing in the config.  Run the same command
    again."  Used by every network git call of the kernel step: the
    firmware clone (sparse and whole), pull, both sparse-checkout sets
    (with a partial clone they fetch blobs), and v4l2loopback's clone and
    pull (no directory cleared there: $d is made by root beforehand).
  * The stop for an embedded-firmware config prints FETCH_WHY when it is
    set, else the old "Fix FIRMWARE_ONLY above."  setup-system's step 6
    stop: "lfs-kernel's message above says why" instead of the guesses
    "(ESP mounted in here? kernel.conf?)".
  * git.kernel.org answers "filtering not recognized by server": the
    sparse clone's --filter=blob:none is ignored and the whole current
    tree comes down (4885 objects) -- the long transfer that broke.  Not
    changed: FIRMWARE_GIT is the user's setting in kernel.conf.
  * kernel.conf documents FETCH_TRIES / FETCH_RETRY_WAIT (commented).

## 1.14.605 -- before the next run: the tools' first install, checked

  * install_pkg's removal read installed.lst with `sort -u "$list"
    2>/dev/null | while`: on a fresh system there is none, and under
    `set -euo pipefail` the failed sort failed the step (reproduced: rc 2).
    lfs-phases runs phases under set -e WITHOUT pipefail, so the run would
    likely have passed -- by luck.  Now `{ [ -f "$list" ] && sort -u
    "$list" || true; } | while`.  Test: the first install under set -euo
    pipefail installs and writes installed.lst.
  * The suite leaked its temporary files: 63 Python snippets call
    tempfile.mkdtemp() and never remove it -- a `make install DESTDIR=`
    tree of 27 MB among them, about 1 GB of /tmp per make check (here
    18 280 of them, 29 GB, filled the disk; on the machine /tmp may be
    RAM).  The preamble exports TMPDIR=/tmp/lfsscratch.XXXXXX (1777, named
    like the counters, which nothing sweeps); cleanup removes it with $T.
    A full make check now leaves no /tmp/tmp* at all.  On the machine,
    once: the old leftovers are /tmp/tmp* dirs owned by root.
  * Looked at and fine, no change:
    - WebKit (browser-mini/-big and every browser account) runs its web
      processes in its own bwrap; nested inside app-sandbox it works here
      (outer pid 1 bwrap, /tmp private; inner --proc mount OK).  The
      suite's "Can't mount proc" (1.14.599) was the suite's namespaces.
    - CONFIG_USER_NS: kernel-sway.sh `need`s it (webkit's sandbox), so a
      kernel without it fails that stack -- bwrap is covered.
    - Signal: APPIMAGE_EXTRACT_AND_RUN=1, no FUSE (fusermount's setuid
      would not work under bwrap's no_new_privs); extracts into the
      sandbox's private /tmp, as it did into /tmp before.

## 1.14.604 -- the tools do not know the name mytools

  * The user: "no fix in packagemanager for that! as mytools will not
    exist in future."  Out again: the old name in install_pkg's removal
    (installed.lst alone decides now), systemtools.sh's removal of the
    home's install_mytools, stacks/mytools* in the Makefile's DROPPED
    (modules-off.sh and packagemanager_install stay), the "called mytools
    before" lines.  The test block checks no tool file says mytools; its
    make-install leftover example is modules-off.sh.
  * The old pieces went by hand (the reply's commands): /usr/bin/mytools,
    /etc/pkgusr/stacks/mytools{,.sh} (+ .shipped, .bak, .new), the home's
    install_mytools, `cfg mytools` in progress/stacks/*.done; git rm in
    the repo; then the systemtools step.

## 1.14.603 -- make_beep; mytools is systemtools, listed as <prefix>_tools

  * stacks/systemtools/make_beep (python3, /usr/bin): `make_beep [length]
    [pause] [repeat]`, seconds (300ms works), defaults 0.35 0.15 3, limits
    0.05-10 / 0-10 / 1-50.  440 Hz with overtones 2/3/4 at .28/.10/.04,
    15 ms raised-cosine attack, a slow fade, a raised-cosine release: no
    click; LOUDNESS 0.45 (peak about a third).  One WAV (tone made once,
    silence between) in a mkstemp file, removed after.  Plays: for every
    runtime dir -- PIPEWIRE_RUNTIME_DIR, XDG_RUNTIME_DIR, then the desktop
    user's (/etc/pkgusr/desktop-user: /run/user/<uid>, /tmp/xdg-<user>,
    /tmp/xdg-<uid>, as syswatch looks) -- pw-play if pipewire-0 accepts a
    connect, paplay on pulse/native; then aplay; then the terminal bell
    and exit 1.  So root plays on the desktop's server.  MAKE_BEEP_WAV:
    write the sound there, play nothing (tests); MAKE_BEEP_DESKTOP_USER_FILE.
  * The rename, by the user's choice ("Named after each system"):
    stacks/mytools -> stacks/systemtools, mytools.sh -> systemtools.sh,
    install_mytools -> install_systemtools, `cfg systemtools`,
    MYTOOLS_* -> SYSTEMTOOLS_*.  The package user was never p_mytools: it
    is p_<desktop user> (p_n76310), so nothing changes hands.  The listing
    command is <collector_prefix>_tools (nimgnu_tools): _tools_cmd in
    install_systemtools, tools_cmd in the listing, the same sed in the
    Makefile's changed-tools report -- collector_prefix from
    packagemanager.conf, trailing _ dropped, "sysgroup" (packagemanager's
    default) when unset or odd.  The listing says the name it runs as
    ($0), headings "the system tools" / "the lfs-pkgusr tools".
  * install_pkg records what it installed in $HOME/installed.lst; a path
    the run before recorded (or <dest>/mytools, the old name) that this
    run does not install, and that the account owns, is removed and said.
    A file no run recorded is never touched.  systemtools.sh removes the
    home's old install_mytools.
  * Makefile DROPPED := stacks/modules-off.sh stacks/mytools.sh
    stacks/mytools packagemanager_install: not installed from the repo,
    removed from /etc/pkgusr/stacks (with .bak/.new/.shipped), and named
    as `git rm -r ...` while the repo has them.  The "modules-off is back"
    FAIL is gone: a leftover is the Makefile's business now.
  * On the machine: make install, then `packagemanager stack base --only
    systemtools --run` (base.stack's entry is new, so the stack runs it):
    installs make_beep and nimgnu_tools, removes /usr/bin/mytools.

## 1.14.602 -- a finished install is no warning

  * lfs-helper, after a package installs: `warn "Installed. Refreshing
    mandb in the background..."` printed "WARN" on stderr for good news.
    Now `ok "Installed (the man page index refreshes in the background)."`.
    The other warn lines were read: all are real warnings or parts of one.
  * NEXT-TASK: after the full run of 12-17 -- the boot entry, make check,
    the cgroup lines in the build logs, the apps in their sandbox.
    `lfs-backup merged` is done (the run's own output).

## 1.14.601 -- cgroup v2 inside the chroot; open tasks tidied

  * The chroot's /sys is a fresh sysfs: /sys/fs/cgroup in it was empty,
    so every build of a full run (all in the chroot) went without the
    1.14.598 cgroup.  lfs: _cgroup_mount(lfs, run) -- if the kernel has
    cgroup2 (/proc/filesystems) and $LFS/sys is mounted, `mount -t
    cgroup2 -o nosuid,nodev,noexec` on $LFS/sys/fs/cgroup (the host's own
    hierarchy); a failure says one line and the builds run as before.
    Called by `chroot prepare` (after the mounts) and `chroot enter`
    (a chroot prepared earlier has none).  Not in _KERNFS (optional:
    the "all mounted" counts stay).  _chroot_unmount takes it off before
    the kernfs (else /sys is busy).
  * lfs-helper _cg_rootname: where /proc/1/root cannot be read (this
    sandbox; not a real machine), LFS_IN_CHROOT=1 (set by `chroot enter`)
    still gives the -in-<dev.ino> name.
  * Tried live: a tmpfs tree with sysfs; mounted, a build cgroup made
    inside it as builds/tsb-in-48.1, entered, ended and removed; `chroot
    unmount` took cgroup, proc, sys, dev off in that order.
  * The private /tmp in the chroot works where $LFS is a mount point
    (the probe says otherwise and it is skipped).
  * The machine's make check of 1.14.600: 941 / 14.  All in the tests:
    - 571/574 (/dev/null put back): Python's stdout is buffered into a
      pipe, stderr not -- the warning came out before the lines printed
      ahead of it.  This sandbox has PYTHONUNBUFFERED=1, the machine not.
      The suite's preamble exports it.  Reproduced here with
      `env -u PYTHONUNBUFFERED` and the export taken out: the same 8.
    - 518 (swbr told the battery levels): syswatch read the machine's
      /sys/power/state and /proc/cmdline, could hibernate, said
      "hibernate in 60 s" instead of "poweroff" -- and WROTE "disk" to
      /sys/power/state; the suite's namespaces refused it, so it fell to
      the stub poweroff.  It also logged into the machine's syslog.  The
      preamble now sets SYSWATCH_POWER_STATE/CMDLINE/LOG=/dev/null,
      SYSWATCH_POWEROFF=/bin/false, ZZZ_STATE/DISK=/dev/null,
      ZZZ_LOGGER=true; a block that needs one sets its own.  syswatch:
      SYSWATCH_LOG, a file instead of syslog.
    - 592: `EUID=0 . bashrc` -- EUID is readonly ("EUID: readonly
      variable", noise); the suite runs as root anyway.
    - "modules-off is back": stacks/modules-off.sh in the user's repo
      (an unzip does not delete): `git rm stacks/modules-off.sh`.
    1.14.601's make check ran with PYTHONUNBUFFERED unset, as on the machine.
  * NEXT-TASK: the stale items (first boot, cursor, boot-entry) moved to
    "Done"; the data partition: no tool runs mkfs.  The suite's old
    "command not found" noise: none left in make check's log.

## 1.14.600 -- a build's own /tmp, /var/tmp and /dev/shm (step 2)

  * lfs-helper: _ns_ok (root, unshare, `unshare --mount --propagation
    private true` works; build_private_tmp=no / LFS_BUILD_PRIVATE_TMP=no
    off), _ns_tmp_dir <acct> -> /tmp/.pkgbuild-<acct>[-in-<root>]
    (LFS_BUILD_TMP_ROOT), _ns_inner (inside the namespace, as root, before
    su): $bt/tmp and $bt/var-tmp 1777; the run's script dir and cwd, if
    under /tmp, bound into $bt/tmp first; /var/tmp bound BEFORE /tmp is
    covered (after it $bt is out of reach); mount --rbind $bt/tmp /tmp;
    a tmpfs on /dev/shm; a failed mount leaves that one shared and says
    so; exec su.  run_phase_as (package users only; root steps unchanged):
    `exec "${_ns[@]}" su - ...` inside the cgroup subshell -- unshare
    execs bash which execs su: one pid, the follower keeps it.  After the
    build, after _cg_done: rm -rf $bt.  $bt is root's 0700.
  * No network cut: cargo/go/meson fetch while building; a test that needs
    the network fails anyway.  No pid namespace: the cgroup already ends
    what a build leaves.
  * Tried live here: inside /tmp held only the bound dir, its file
    readable, junk in /tmp and /var/tmp landed in $bt, /dev/shm empty,
    the host's /tmp untouched and no mount leaked.
  * The suite exports LFS_BUILD_PRIVATE_TMP=no (stub builds write marks
    into $T under /tmp); its own block turns it on.  One new block.

## 1.14.599 -- the application accounts' programs in namespaces of their own

  * stacks/app-sandbox (new; app-users.sh installs it as /usr/bin/app-sandbox,
    APP_USERS_SANDBOX_SRC/_DST): runs as the account, bwrap --ro-bind / /,
    --dev-bind /dev, --proc /proc, --tmpfs /tmp /dev/shm (/var/tmp if
    there), --unshare-pid --unshare-ipc --die-with-parent, --unshare-net
    with --no-net; writable binds: $HOME (after the tmpfs: a private=yes
    home in /dev/shm works), every hub dir it may write (-w); into its /tmp:
    one find over the real /tmp for entries it owns or whose gid is one of
    its groups (the user's runtime dir via <prefix>xdg-runtime -- wayland,
    pipewire, the player; /tmp/open-<acct> via its own group; its
    /tmp/runtime-<acct>), not links, not .X11-unix and friends.  A stat per
    entry took minutes on the sandbox's 18k-entry /tmp.
  * Off: app_sandbox=no in /etc/pkgusr/packagemanager.conf (read at each
    start).  No bwrap, or bwrap refusing the real arguments (probed with
    them: a container refused --proc), runs the program without, says so on
    stderr and to syslog.  --show [--no-net] [<account>] (su to it).
  * App lines: sandbox=yes|no, net=yes|no (_APP_KEYS, checked yes/no);
    _app_line appends private | sandbox | net only as far as one differs
    (a plain line is unchanged); app-users.sh reads f11/f12 and passes
    --no-sandbox/--no-net to `user launcher`; _write_launcher(sandbox,
    net); the template: SANDBOX=/NET=, _sbx in front of the program
    (APP_SANDBOX_BIN, default /usr/bin/app-sandbox; missing: warned, run
    without).  net=no on libreoffice and tesseract.
  * base.stack: `book bubblewrap` before app-users.
  * Tried live here (bwrap 0.9, unprivileged): /tmp held only the shared
    dir, a root file in /tmp gone, its hub dir writable, another not, /usr
    read-only, 5 processes, empty /dev/shm, --no-net: lo only; four
    generated launchers through it (plain, net=no, private, sandbox=no).
  * Older launcher tests run with APP_SANDBOX_BIN=/nonexistent (on the
    machine the real one would hide their fakes in /tmp).
  * Tests: one new block.

## 1.14.598 -- a cgroup per build (step 1 of cgroups/namespaces)

  * lfs-helper: CG_ROOT (LFS_CGROUP_ROOT), _cg_ok, _cg_enable (cpu memory
    pids, one write each: one missing would fail a combined write),
    _cg_build_new <acct> -> builds/<acct>[-in-<dev.ino> in a tree]; sets
    cpu.weight (build_cpu_weight=20), memory.high/max (build_memory_high=,
    build_memory_max=, unset) from /etc/pkgusr/packagemanager.conf
    (LFS_PM_CONF).  run_phase_as: the run is a subshell that enters the
    cgroup and writes its pid; `exec su` (or the root eval) inside it.
    _cg_follow (background, root) walks the tree under that pid (ps
    pid/ppid) and moves back what is elsewhere: pam_elogind, where it is
    in su's stack, gives the new session its own cgroup and moves su.
    _cg_done (after the run, before _stop_build_leftovers): follower
    stopped, "# <acct> used: CPU 2h10m (13.0 cores on average), peak
    memory 6.2 GiB" said and appended to the log, _cg_end: cgroup.kill
    what is left (warned), rmdir.
  * lfs-helper builds [--pause|--resume] [<acct>]: running builds, procs,
    memory now, CPU so far, PAUSED (cgroup.freeze / cgroup.events).
  * lfs-kernel: row `cgroups` (CGROUPS MEMCG CGROUP_SCHED FAIR_GROUP_SCHED
    CGROUP_PIDS), in the P14s row.
  * Tried live on the sandbox's cgroup2 (kernel 6.18, hybrid, no
    controllers): made, entered, a child moved out was moved back by the
    follower, a setsid daemon left behind was killed by cgroup.kill, rmdir.
  * Next (the user's interest, step 3): app accounts.  Their memory is
    already private (other uid: no ptrace, no /proc/<pid>/mem); cgroups
    add LIMITS.  The launcher runs as the desktop user, who cannot move a
    process out of its cgroup (common-ancestor rule) -- a root hook at
    login (pam_exec, already used for su) puts the session into a cgroup
    delegated to the user; launchers then make apps/<u_x> below it.
  * Tests: one new block.

## 1.14.597 -- after a wake, the Wi-Fi the wake took down comes back up

  * syswatch (root daemon): class Wake.  asleep_total() = BOOTTIME -
    MONOTONIC; a jump > 2 s is a wake (suspend or hibernate).  Wireless
    interfaces (wireless/ or phy80211 in /sys/class/net/X) up before and
    down after: `ip link set dev X up` each pass for WAKE_RETRY (60) s,
    logs "woke after N s asleep", "X: up again after the wake", or
    "still down ... by hand: ip link set dev X up".  Down before: left.
    The loop polls every 2 s while one is pending.
  * Why: wiphy_resume failing makes cfg80211_shutdown_all_interfaces
    close it; mt7925 resets itself (firmware reloaded) but nothing opens
    the interface.  Upstream added mt7925_pci_restore for S4 (2025); the
    PCI restore passes here, mac80211's reconfig times out.  zzz test
    passes (no power loss).  The earlier black screen did not come back
    this time: no amdgpu change for now.
  * SYSWATCH_NET / SYSWATCH_IP for tests.  Tests: one new block.

## 1.14.596 -- zzz test, zzz hibernate shutdown, a log of both ends

  * zzz test: /sys/power/disk to test_resume, hibernate, set back; says
    "back -- every driver came back; a black real wake is the power-on".
  * zzz hibernate shutdown: a plain power-off instead of the firmware's S4.
    The mode is part of the image, so it is set back after waking.
  * logger -t zzz "going down (hibernate, mode M)" + sleep 1 + sync before,
    "back (...)" after: after a black screen, wait a minute, then
    grep 'zzz:' /var/log/sys.log.  sleep_as returns now (exit at the case).
  * zzz status: the mode, and the test.  power-perms already gave
    /sys/power/disk to the power group.
  * Open: amdgpu and mt7925e are built in, so the boot kernel starts both
    before it loads the image.  Asked the user for: zzz test; the log after
    a minute's wait; one boot with nomodeset added in rEFInd.  If nomodeset
    wakes: amdgpu as a module (loaded after the resume point) is the fix.
  * Tests: one new block.

## 1.14.595 -- cursor without a password; `mytools` lists your tools

  * cursor: root once (su), then the setting's files are the desktop
    user's (chown to /etc/pkgusr/desktop-user, else who asked):
    /etc/sysconfig/cursor, /etc/glib-2.0/settings/defaults, our
    index.theme.  user_can_write -> settings_write, no su.
  * GTK: no more schema override + glib-compile-schemas (root-only).
    cursor.sh exports GSETTINGS_BACKEND=keyfile when unset and no dconf
    module; GLib's keyfile backend reads /etc/glib-2.0/settings/defaults
    (tested here: GLib 2.80 reads it, no compile).  Only the cursor keys
    of [org/gnome/desktop/interface] are written; the rest kept.  A 1.14.589
    override of ours is removed and the schemas recompiled.
    awk on a missing file stops before END in mawk: read /dev/null instead.
  * cursor --setup (root): an existing setting brought up to date and
    handed over; the mytools step runs it (6b), so no prompt at all.
  * stacks/mytools/mytools (new, /usr/bin): your tools from install_mytools
    SOURCES, sorted -- the "# <name> -- " line of each (or the docstring's;
    else the "# <name>: " comment above its SOURCES line: sway_start,
    seatd-user), [root] for /usr/sbin, [not installed], changed ones and
    the step; then the system's tools from /usr/share/lfs-pkgusr/tools with
    their man page NAME.  `mytools <name>`: the usage lines of its header.
    Reads, never runs a tool.  MYTOOLS_ROOT for tests.
  * Tests: one new block; the 1.14.589 block checks the keyfile defaults.

## 1.14.594 -- your tools after an update; mirror on a plugged-in screen

  * Makefile install: names the mytools `file` sources that differ from
    the installed copies (or are new beside them) and the step:
    `packagemanager stack base --only mytools --run`.  make install only
    copies stacks/mytools/; the host kept 1.14.562's cursor.
  * mirror: no argument shows the laptop's panel (eDP/LVDS/DSI), not the
    focused screen -- the plugged-in one gets a workspace and the focus can
    follow the mouse there.  After wl-mirror's window appears, win_where
    checks it is full screen on <to>; if not, `[pid=] fullscreen disable,
    move container to output <to>, fullscreen enable`.  wl-mirror's output
    goes to $XDG_RUNTIME_DIR/mirror.log, its last lines shown when it ends
    at once.  Focus goes to the mirrored screen when you were on <to>.
  * packagemanager: `access:` not printed with --quiet; the runtime dir
    line says the old mode too.
  * Tests: one new block.

## 1.14.593 -- an orange CHROOT

  * _bashrc_text: "CHROOT: " in orange (256-colour 208) before the red or
    green user name.
  * install_shell_startup_files: an unedited earlier full /etc/bashrc is
    replaced too -- by md5 (1.14.592's: b9441704...), so the next
    install-profile (shell-env step) brings the new prompt; edited stays.
  * Told to the user, not ours: the udev rule `setfacl -m u:30000:---
    /dev/pcmC1D0c` fails because the node is /dev/snd/pcmC1D0c (`/dev/%k`
    instead of `$devnode`) -- it never worked on the host either; use the
    account name, all capture devices (card numbers move).  Kernel line:
    drop space_cache=v2 amd_iommu=pt iommu=on raid=noautodetect
    fbcon=scrollback:1m (iommu=pt is the spelling if passthrough wanted).

## 1.14.592 -- a password is a crypt hash; CHROOT in the prompt; network first

  * lfs-helper _has_password and lfs _tree_has_password: usable only for
    a crypt hash (`$id$...`) or a 13-character DES hash.  LFS's pwconv
    leaves `x` in root's shadow field; passwd -S calls that P and the old
    pattern took it too -- `lfs run --setup-system` never asked root's
    password, init-accounts set none, health said "root and n76310 have
    passwords", and the booted system had no root login.
  * _SS_BEFORE_BUILD adds network: `check net-wifi` (step 7) reads the
    backup's ifconfig.* / wpa_supplicant-*.conf; restored at step 8 since
    1.14.584, so the check found none -- first boot: wpa_supplicant FAIL.
  * _bashrc_text: "CHROOT: " in front of the prompt when LFS_IN_CHROOT is
    set (lfs enter) or / is not /proc/1/root.
  * Not ours, told to the user: a udev rule of theirs runs `setfacl -m
    u:30000:--- /dev/pcmC1D0c` (numeric uid from the old system, another
    account here; and it failed); ALSA "Restoring volumes FAIL" on the
    first boot (no saved state yet); kernel line: amd_iommu=pt is no
    option (iommu=pt), space_cache=v2 and raid=noautodetect are not
    kernel parameters, fbcon=scrollback is gone.
  * Tests: one new block; the 1.14.558/584 blocks follow.

## 1.14.591 -- one /etc/bashrc, one writer

  * lfs-helper: _bashrc_text (BLFS's page: dircolors, ls/grep colour, the
    red/green prompt, bash-completion, `complete -A user su ...`, with the
    `[ -z "$PS1" ] && return` guard and readline.sh; first line "# Begin
    /etc/bashrc", which app-users looks for).  install_shell_startup_files
    writes it if absent, and replaces _bashrc_short_old -- the short one it
    wrote before, byte for byte -- an edited file is kept.
  * stacks/shell-env.sh step 2: `lfs-helper install-profile` instead of
    its own heredoc (which went to /etc/bashrc.new when one existed).
  * lfs-kernel boot-entry: "its config config-7.3.9" once (the name and
    the path were run together); "the running kernel" (in a chroot the
    host's).
  * Tests: one new block; the 1.14.97 shell block reads _bashrc_text.
    937 / 0.

## 1.14.590 -- what a stack step writes is not yours; health names its .new

  * lfs-helper _not_yours: a path a step under /etc/pkgusr/stacks/*.sh
    writes by name (`> /usr/...` or `/opt/...`, _step_targets_load, read
    once) is regenerated, not unclaimed -- new archives leave it out.
  * lfs-backup 1.3.22 restore: the same list from the TARGET's stacks;
    system entries on it are skipped and listed ("left to the stack steps
    that write them") -- for archives made before.
  * lfs-helper health: the .new line names the files (first three) and
    says diff/keep/rm; the lfs-backup merge hint only when one is outside
    /etc/pkgusr/stacks (those come from `make install` for an edited
    stack file).
  * Tests: one new block; the 1.14.579 health expectation follows.
    936 / 0.

## 1.14.589 -- the cursor before sway, everywhere; resume= where rEFInd reads it

  * stacks/mytools/cursor: one setting, /etc/sysconfig/cursor
    (XCURSOR_THEME, XCURSOR_SIZE), written by root (`cursor --system T S`;
    as a user `cursor <size>` asks root's password through su, a hotkey
    without a terminal changes sway only) to: /etc/profile.d/cursor.sh
    (every login, every account, before sway), a GSettings vendor override
    /usr/share/glib-2.0/schemas/90_cursor.gschema.override (GTK 3/4 on
    Wayland read org.gnome.desktop.interface; no dconf here, so the
    schema default was 24 whatever else said) compiled as the owner of
    gschemas.compiled, and /usr/share/icons/default/index.theme (only
    ours or none).  Then sway live + the config's seat line as before.
    The current size: the sway line if there is one, else the setting.
    CURSOR_ROOT for tests.  Theme default Adwaita when installed.
  * packagemanager launchers pass XCURSOR_* only when there is no
    /etc/sysconfig/cursor (the account's login reads it; the session's
    value would be the old one).  Regenerated with the app accounts.
  * lfs-kernel boot-entry: the config of $KERNEL_NAME's own version
    (_kimg_version), not the newest config-*; prints "vmlinuz is X, its
    config Y; running now: Z".  _write_refind_linux_conf: a file with no
    option line gets the two default lines (an empty file stayed empty).
    _refind_conf/_refind_entries/_refind_conf_resume: refind.conf
    menuentries whose loader is in this ESP directory get resume= and
    resume_offset= set on their options line (other tokens kept, commented
    lines and other directories untouched, refind.conf.bak once); dry run
    says "would set".  LFS_ESP_MOUNT for tests.
  * Tests: one new block; the 1.14.562 cursor block runs with CURSOR_ROOT.
    935 / 0.

## 1.14.588 -- no question at night; what the backup replaced; mirror

  * packagemanager: `--yes` on ANY command exports PM_YES and
    LFS_ASSUME_YES before it runs (only the stack command did) -- the
    bootstrap's `install git --run --yes` ran install-profile, whose
    confirm_change asked [Y/n].  lfs-helper setup-system --run exports
    both for the whole run.
  * lfs-backup 1.3.21: merge keeps every live file it replaces in
    /var/lib/lfs-backup/merged/<YYYYmmdd-HHMMSS>/<path> (cp -p, dir 700)
    and logs `<run>\t<took|merged|kept|left>\t<path>` to
    /var/lib/lfs-backup/merged.log (600) -- auto and interactive (k, m,
    take).  New: `lfs-backup merged [--diff]`.  setup-system ends with one
    line: took / merged / left counts and the command (_ss_merge_summary).
  * stacks/mytools/mirror (installed by mytools to /usr/bin): `mirror`
    (focused output full screen on the one other), `mirror <from> [<to>]`,
    `mirror region [<to>]` (slurp -f '%x,%y %wx%h %o'), `mirror off`,
    `mirror list`.  wl-mirror --fullscreen-output <to>, started with
    setsid -f; waits for its window (get_tree, pid), then `swaymsg focus
    output <from>`.  Needs swaymsg, wl-mirror, jq.
  * NEXT-TASK: the user's done items moved out.
  * Tests: one new block.  934 / 0.  A full `make check` now takes longer
    than 10 minutes here: run it in the background.

## 1.14.587 -- the backup defaults to /root; --setup-system asks for it

  * lfs: _BACKUP_DEFAULT="/root" (where lfs-backup create writes it);
    _backup_archive_setting(cfg): the setting, /root when unset, '' for
    'none' (kept as the word: empty means the default).  The session key
    offers /root; `lfs config backup_archive none` and the prompt's 'none'
    store "none".  _install_backup_archive copies the default's newest on
    every entry; a missing one is only an error when set explicitly.
  * The fresh-build summary shows `backup_archive = /root (default)  ->
    <file>` or "no lfs-backup-*.tar.gz there".
  * _run_ask_backup (first in --setup-system, before the passwords): says
    the one found; none found and a terminal -> asks (file or folder,
    enter = none), saves the answer; none / no terminal -> says steps 3, 4,
    8 are skipped.
  * Tests: one new block.  933 / 0.

## 1.14.586 -- a decided directory's newer version takes its group

  * lfs-helper _collector_decided: when neither the directory nor an
    ancestor is decided, _collector_decided_newer: per ancestor, a
    decided path whose components match with each version (first
    digit.digit on) replaced by * (5.44 -> *, python3.14 -> python*,
    xsl-stylesheets-nons-1.79.2 -> xsl-stylesheets-nons-*); the first
    differing component must be NEWER (sort -V), and when both versioned
    directories exist their owners must match (gtk-3.0 p_gtk3 vs gtk-4.0
    p_gtk4: two trees).  Says "<old> was decided as <g> -- a newer version
    of it".  Used by share_new_dir_with_tree_owner ("decided before") and
    choose_collector_group: only when a package needs the directory.  The
    new path is then recorded in the map as usual.
  * Tests: one new block.  932 / 0.

## 1.14.585 -- export-groups: the system as it is

  * cmd_export_groups: dir lines only from disk (group with the prefix),
    group lines only from /etc/group.  The map is no longer appended --
    import-groups writes every imported dir line into it, so each export
    carried every decision ever imported (nimgnu_gles, nimgnu_libav*:
    25 dir lines with no group on the system).  Left out: package homes
    (pkgusr_roots: the old p_nimgnu_* accounts' homes) and directories a
    service account owns (owner not root / PKGUSR_PREFIX / cfg_: fcron's
    spool), said in the output.  A count of map lines not on disk.
  * export-groups --stale [--run]: _map_not_on_disk lists them; --run
    drops them from the map, copy in collector-map.bak.  They still
    steered "decided before" for a directory created later.
  * Tests: one new block; the old "filesystem is the authority" grep
    follows.  931 / 0.

## 1.14.584 -- the backup's rest after the build; systemctl starts; /tmp

  * lfs-helper setup-system: _SS_BEFORE_BUILD="tools,build,dev,boot" --
    step 3 is `restore --only` those (what 5-7 read: kernel.conf, stack
    confs, packagemanager.conf, session, groups export, dev hubs, fstab).
    Step 8: `restore --skip BEFORE [--make-dirs]` (after a failed 7 also
    --skip init,yours) and `restore --missing-only --only BEFORE
    [--make-dirs]`, then the merge.  Step names: "the build's settings",
    "your files".
  * blfs: _SYSTEMCTL_START_RE + _service_start(): `systemctl
    [--x] start|restart|reload|try-restart|reload-or-restart|enable --now
    unit` is skipped like an init.d start, with what is chained to it.
  * lfs-helper _sweep_build_tmp <acct> (after _stop_build_leftovers in
    run_phase_as): removes top-level entries of /tmp and /var/tmp the
    package/config account owns (LFS_SWEEP_TMP_DIRS for tests).  The
    xdg-p_* dirs come from a login shell's profile (`su -`), likely the
    user's own /etc/profile restored at step 3.
  * lfs-helper clean-tmp [--run]: the same for what is there, skipping
    accounts with a build running; and staged scripts older than an hour
    in /tmp/packagemanager/{install_files,stack_files} (LFS_PM_TMP).
  * packagemanager run_pm_install: on success _drop_staged_script(path)
    removes the copy under TMP_DIR (the package home has its own).
    /tmp/packagemanager keeps: scripts of packages not installed (a cache:
    generating them is slow), plans/ and last_run.json (dry run -> --run),
    make-ca.log, migrations.log.
  * Tests: one new block; the two setup-system order blocks follow.
    930 / 0.

## 1.14.583 -- backup_archive on the host; a configuration does not force an existing file

  * lfs: session/config key backup_archive (a file, or a folder: the
    newest lfs-backup-*.tar.gz; validated by lfs config and the session
    prompt).  _backup_archive_src, _install_backup_archive: on every
    chroot entry the archive is copied to $LFS/root (600 root, via .part,
    not its mtime -- setup-system takes the newest; an identical copy is
    left).  run --setup-system names it at the start, or says how to set
    it; the enter hint names `lfs config backup_archive`.
  * blfs _guard_config_overwrites (config_cmds, last): `cat > F << X` and
    `cat << X > F` become `pkgusr_config_write F << X` -- not inside a
    heredoc body, not `>>`, not comments.
  * lfs-phases pkgusr_config_write: writes when it may (or the file is
    missing); an existing file it may not write is left alone with a note
    and the first 20 lines the page would write; returns 0.
  * lfs-helper script_write_targets knows pkgusr_config_write (the lease
    still lends elogind's /etc/nsswitch.conf).  NOTE: the awk program
    there is single-quoted -- no apostrophes in its comments.
  * Tests: one new block; 1.14.262 and 1.14.572 follow.  929 / 0.

## 1.14.582 -- lfs run --setup-system

  * lfs: `lfs run --setup-system` (and build-system run): every question
    at the start -- the fresh-build check, then the passwords for root and
    main_user= the tree has none for (_tree_has_password), asked twice,
    hashed at once (_pw_hash: openssl passwd -6 -stdin, else crypt; plain
    only if neither) and kept in the process -- plus a warning when
    $LFS/root holds no lfs-backup-*.tar.gz.  At the chroot: `bash --login
    -c 'lfs-helper setup-system --run'`, the passwords on a pipe
    (os.pipe, pass_fds, LFS_SS_PW_FD=<n>; never argv or env), then
    "exit N after Xh YYm ZZs" and exit with setup-system's code.
    cmd_bs_chroot enter takes args.command / args.pw_lines, returns rc.
  * lfs-helper setup-system: _ss_pw_from_fd reads "<user>\t<e|p>\t<s>",
    closes the fd, sets _SS_PW_SET (nothing asked again); _set_password
    takes a third arg (chpasswd -e for a hash).  _ss_pw_reminder: a fat
    box for root / the main user still without a password, after health
    at both ends of the run.
  * Tests: one new block.  928 / 0.

## 1.14.581 -- the main user is 1000; a restored hub is a repository; host processes are no builds

  * lfs-helper: init-accounts makes the main user with uid _main_uid
    (main_uid= in packagemanager.conf, default 1000) and its own group with
    the same gid -- useradd took the highest uid + 1, inside the package
    users' 10000 range.  A taken 1000: warned, next free.
  * lfs-helper renumber-user [<user>] [--uid N] [--exclude DIR] [--run]:
    groupmod (its own group only), usermod, then chown/chgrp of every file
    with the old numbers on each local disk mount (ext*, btrfs, xfs, f2fs
    ...), each walked alone, other mounts pruned; never $LFS (/mnt/lfs).
    Dry: counts per disk.  Refuses while the user has processes.
    LFS_RENUMBER_MOUNTS for tests.  health: "<main> has uid N".
  * lfs-backup 1.3.20: restore makes refs/, refs/heads, refs/tags,
    objects/info, objects/pack for every restored git directory (by a
    restored or identical HEAD), owned and moded like it -- the archive
    carries files only, and a hub with packed-refs came back without
    refs/: "fatal: repository '...' does not exist" (reproduced).
  * packagemanager dev --setup repairs such a hub (_git_dir_missing,
    _git_dir_repair); lfs-phases passes over a hub without refs/ or
    objects/ for url= (note), and says so when a clone fails; health
    counts it as no usable hub.
  * _builds_now: only processes whose root is ours (/proc/<pid>/root vs
    /): in the chroot the host's n76310 (10316) read as p_popt, "building
    now: popt".
  * Tests: one new block; the 1.14.580 block follows (a hub needs refs/).
    927 / 0.

## 1.14.580 -- what a stack builds, counted; a clean --status; a dev hub that is not here

  * PACKAGES counts what the stack builds (_stack_pkg_counts): a book
    package when installed, or when an entry NOT yet done has it in its
    plan -- recommended deps a done plan skipped (duktape, poetry-core ...)
    no longer inflate totals; git and tar entries count as one package of
    their own file (sway read 1/1).  The walk cache keeps every pulling
    entry per package (_DEP_BY; old 3-field caches still load).  "-" for
    a file with none.
  * --status: "entries: x of y done -- next: <entry>" (next judged like
    the table: done by any stack), "to build: N (...) -- the next run
    builds them", "behind" with "a run does not update them" and the
    command, "avoided", then the overview.  Gone: the packages line (the
    table's total), "to build (missing)" (every unbuilt recommended dep),
    the state file, the "read from svn" notes.
  * lfs-phases: a dev source path that is not here is passed over -- the
    build takes url= with a note.  lfs-helper health names dev sources
    without their hub.  dev --setup: neither hub nor checkout -> clone the
    checkout from the stack's url= (as the desktop user), then --hub.
  * The user's --status paste was from the old host: its "behind" (shadow,
    linux-pam, gst10-libav, gst10-plugins-ugly, openssh) is real there.
  * Tests: one new block; 1.14.223 and the status-shape test follow.
    926 / 0.

## 1.14.579 -- packages per stack, the plan's progress, health; fcron, shadow-pam, the booted kernel

  * packagemanager overview: a PACKAGES column (installed of all the entries
    pull in, per stack file) from the walk --status keeps
    (/var/cache/pkgusr/stack-walk-<key>.json: entries, avoid, book, blfs
    version; _DEP_OWNER = the file whose entry pulled a package first);
    setup-system primes it in the background at step 7.  The running
    entry shows "package i of N: <nv>" (install writes PM_STACK_PLAN_FILE
    = <stack>.plan per step).  Failures from every stack's .failed
    (_stack_failed_any: diag's dmidecode was in system.failed), named
    under the table.
  * One judgement (_pkg_state): an LFS-built package against the LFS book
    (as `info`), others _book_state; --status's table and "behind" both
    use it (shadow was "update available" there, "current" in info).
  * resolve_script asks blfs for unprefix_pkgusr(user): `script fetch
    shadow` asked for "p_shadow", so shadow-pam never got the Shadow page,
    /etc/pam.d/su was never written, app-users failed.
  * blfs _comment_service_starts: `/etc/rc.d/init.d/<x> start|restart|
    reload` in a configure section is skipped with what is chained to it
    (fcron started its daemon in the chroot and ran `fcrontab -u systab` as
    p_fcron; systab is cfg fcron-periodic's).
  * net-wifi: the nf_tables/ip_tables check reads the config of the kernel
    this system boots (ESP of kernel.local/kernel.conf, /boot, then
    /proc/config.gz), not the host's modules: a built-in nf_tables read "no".
  * lfs-phases: a local dev source that cannot be cloned says not there /
    not readable by the account (ls -ld, chmod -R a+rX) / git's reason,
    instead of GitHub's 401 story.
  * lfs-helper health (and at the end of setup-system, also after a
    failed step 7): passwords, devices, kernel + boot entry, fstab's /,
    the stack's failures, collector map conflicts, .new files in /etc.
  * The user's proposal (pre-create collector dirs, add each package to
    every collector group, revert on failure) answered in the reply: not
    taken -- it would give every package write access everywhere shared.
  * Tests: one new block; 1.14.466/576 follow.  925 / 0.

## 1.14.578 -- a build that has not finished is not installed; what is being built now

  * lfs-helper cmd_pm_install writes <home>/.pkgusr-building (the
    name_version, the start) after staging install_last; _record_installed
    removes it when every phase succeeded.  The marker seeding (1.14.273/
    .433) skips while it is there: a failed attempt's manifest is no
    earlier install.
  * packagemanager: User.state is "not installed" while a first build has
    not finished (no .pkgusr-installed); _install_finished is False while
    one began; _book_state says "building now" (the account has
    processes, _builds_now) or "unfinished", INSTALLED being what finished.
    "llvm 22.1.8 current" while it compiled -- /etc/clang/*.cfg, written
    before the build, read as installed.
  * _builds_now(): package accounts with processes, the oldest start;
    `stack --overview` lists them ("building now: llvm (since 21:05)"),
    stack run or not, so setup-system's plan shows them too.
  * Why the overview showed 0 done and no run while llvm built is not
    known (no stack run had written .current); the building-now line
    covers it whatever started the build.
  * Tests: one new block.  924 / 0.

## 1.14.577 -- failed entries name a log and why; app entries wait for PAM; one run at a time

  * packagemanager: cfg/check/app entries run with `run-script --log
    logs/stacks/<stack>/<kind>-<target>.log` (the last run of each);
    _stack_failed_note names it ("log: ..."), a git/tar entry names its
    package's log/.  `errors` prints up to three reason lines from each
    log (_log_reason: !!, error, not found, failed ...; newest file of a
    log directory).
  * One stack run at a time: _stack_runs_alive() reads every
    progress/stacks/*.current with a live pid; a run refuses while one
    goes on.
  * app-users.sh: with APP_USERS_ONLY (an `app` entry) a missing
    /etc/pam.d/su is a note -- shadow-pam (base.stack) writes it later and
    cfg app-users still fails on it.  All of sway.stack's app entries had
    failed on it in a fresh build.
  * check net-wifi moved from network.stack to services.stack, after
    cfg bootscripts (it failed on "no wpa service" every fresh build).
  * lfs-helper _setid_apply / cmd_setid: mode "-" keeps the file's mode
    (fcrondyn, fcronsighup: "still reads '755 root:p_fcron', not '-
    root:p_fcron'").
  * Open, waiting for the next run's logs: why shadow-pam, fcron and
    mpv-extended failed (12-12 run; the user restarts from the
    chroot_done snapshot).
  * Tests: one new block; the 1.14.153 wifi test follows.  923 / 0.

## 1.14.576 -- an overview per stack; the desktop before webkitgtk; two browser accounts

  * packagemanager `stack <name> --overview`: per stack file (entries carry
    `_file` from the parser) done / failed / left, a total, and the entry a
    live run is on -- `<stack>.current` (key, pid, time), written at each
    loop top and removed at the end; a dead pid is no run.  --status prints
    the same table after "next".  _stack_done_any() shared.
  * lfs-helper setup-system: `setup-system.running` (step, pid, since) at
    each _ss_head; the plan marks "running now", shows step 7 per stack,
    says a run is going on; a second --run is refused.  The table again
    after step 7.
  * sway.stack order: wayland; the compositor, its tools, foot, fonts;
    then media (webkitgtk, mpv, mpv-extended), audio, wf-recorder (after
    pipewire, 1.14.208's rule), sdl3, your programs, the accounts.  The
    1.14.223 test now wants media AFTER the compositor.
  * needs=: a need that failed earlier in the run but is installed now no
    longer skips the entry (mpv-extended "needs mpv" with mpv there).
  * sway.stack: u_browser runs browser-mini and google; u_browser-big
    (new) runs browser-big and duckduckgo with the camera.  Its logins
    start fresh -- the old profile stays in u_browser's home.
  * Tests: one new block; three older ones follow.  922 PASS, 0 FAIL.

## 1.14.575 -- setup-system asks first, then runs unattended; ESP_CHROOT; the webcam

  * setup-system asks the passwords before step 1 (_ss_read_password,
    from /dev/tty, twice) and keeps them unexported until step 2, where
    cmd_init_accounts sets them with chpasswd (_set_password, _SS_PW_SET);
    an empty answer is named for later.  Steps 4 and 8 run
    `lfs-backup merge --auto`; `--ask` brings back one by one.
  * lfs-backup 1.3.19 `merge --auto`: every .new taken, /etc/fstab as m
    (fstab_merge), the account databases (ALWAYS_NEW) stay .new, listed.
  * lfs-kernel: ESP_CHROOT (kernel.conf, default auto = basename of
    kernel.conf's ESP + -dev) instead of the name question; the question
    stays for ESP_CHROOT=ask or an unusable name.  _esp_dir_whose: empty /
    ours / gone (entry's root on no disk: replaced) / host (root= of
    /proc/cmdline, or _ESP_HOSTDIR: never) / other (only with
    ESP_CHROOT_REPLACE=yes or --replace-esp).  A gone or allowed kernel
    in kernel.local's own directory is replaced in place.
  * sway.stack: browser-big share=display,audio,camera (u_browser joins
    video; the account's access is the union of its lines).
  * gitsync (the user's script) parses backup.conf itself and still
    rejects `~` alone in [app] (lfs-backup takes it as the whole home since
    1.3.15): a message for the gitsync chat, nothing changed here.
  * Tests: one new block; setup-system's order test and the 1.14.468/472
    ESP tests follow.  921 PASS, 0 FAIL.

## 1.14.574 -- a check wrote over /dev/null; created dirs read the file; mpv-extended

  * THE CAUSE of both broken /dev/null (the 43-byte file of 1.14.571 and
    the empty one that failed 124 entries of one stack run): gdk-pixbuf's
    expect= ran `gdk-pixbuf-pixdata x.png /dev/null` as root.  It saves
    through g_file_set_contents -- a new file renamed over the target -- so
    /dev/null became a regular file, the host's too (the tree's /dev is a
    bind mount).  It was not an rm -rf; 1.14.571's message said so wrongly.
    The check now writes into a mktemp -d directory.
  * packagemanager: _run_probe runs every expect=/when= (the only
    `bash -c` left); _dev_guard looks at null/zero/random/urandom after it
    and after each stack entry (loop top for the previous one, and after
    the last), puts a wrong node back with mknod and names what ran.  A
    check that did it fails without the rebuild-once; an entry that did it
    is unmarked done and noted failed (_stack_blame_dev).  _DEV_DIR is the
    test hook.
  * lfs-helper _check_dev_nodes and lfs _refuse_broken_dev put the nodes
    back as root; only a node that cannot be put back stops.
  * lfs-helper share_new_dir_with_tree_owner (a directory the build
    CREATES) reads the import file and the map through _collector_decided
    before asking -- /usr/share/icons/handhelds and /etc/fonts/conf.avail
    were asked about though the export named them -- and records its
    answers (_record_collector_dir); export-groups had missed them.
  * lfs-phases: inside prepare_pkg, mkdir of a directory that is already
    there is a no-op with a note (Xorg Fonts' retry: "mkdir: cannot create
    directory 'font': File exists").
  * mpv-extended replaces umpv: git entry in media.stack (needs=mpv);
    access kind `player` (umpv accepted), group <prefix>share-player
    (groupmod -n from share-umpv, _rename_share_umpv); app-users.sh writes
    MPVX_USER/MPVX_SHARE=group/MPVX_GROUP into the login profile, removes
    its umpv-shared.lua, and hints `exec mpv-extended -b`.  The video sites
    use --player /usr/bin/mpv-extended; [mpv] install_after (umpv) and the
    u_mpv umpv launcher are gone.  Dev source: `packagemanager dev
    mpv-extended --hub ~/Git/mpv-extended --run`.
  * Tests: the 571 block tests the repair (root) and the stop (nobody);
    one new block; the umpv tests follow the rename.  920 PASS, 0 FAIL.

## 1.14.573 -- what m writes; a countdown on time left; X.Org's second home

  * lfs-backup 1.3.18 merge, /etc/fstab: the screen shows the diff of what
    m writes and the backup's / and swap lines it leaves out; m writes it
    (no second y/N); d shows the raw live/backup diff.
  * syswatch: seconds_left (energy now / EMA of the draw, alpha 0.3);
    the countdown starts at CRITICAL_RESERVE (45) + CRITICAL_GRACE (60)
    seconds left or at CRITICAL %; it lasts the time left minus the
    reserve, min(10, GRACE) to GRACE; at most the reserve + 5 s left, or
    0 %: "now" at once.  Said every 5 s (the loop wakes every 5 s and at
    the deadline while counting down).  State keeps deadline= (an old
    pending= is read as its start + 60).
  * lfs-phases _pp_mirrors_for: www.x.org/pub -> xorg.freedesktop.org
    archive/ and releases/ (and the other way round for releases/).

## 1.14.572 -- power: a root the kernel finds, hibernation, one place

  * lfs-kernel: _kdev_spec (UUID=/LABEL=//dev -> PARTUUID= via blkid),
    _root_options uses it; _resume_options (CONFIG_HIBERNATION=y in the
    kernel's config + a swap line in fstab: resume=PARTUUID=, and for a
    file resume_offset= from btrfs map-swapfile -r, else
    /etc/pkgusr/swap-resume ($LFS_SWAP_RESUME), else filefrag on non-btrfs);
    _boot_options; _write_refind_linux_conf updates an existing entry's
    root/rootfstype/rootflags/resume/resume_offset in every line, keeps the
    rest and ro/rw, .bak; _esp_dir_is_ours accepts any spelling of this
    root.  Row `hibernate` (HIBERNATION=y).  `lfs-kernel boot-entry
    [--run]` (newest $ESP/config-* decides resume=).
  * lfs: _ensure_swapfile records file= and resume_offset= in the tree's
    /etc/pkgusr/swap-resume; the rEFInd stanzas say root=PARTUUID=.  The
    chroot banner names `lfs-helper setup-system --run` (build-all is its
    step 1) and reminds of a missing backup archive in $LFS/root.
  * syswatch: CRITICAL_ACTION default hibernate (conf and DEFAULTS);
    action() says what will happen (poweroff where hibernation cannot come
    back) -- the warning and "called off" use it.
  * mytools `zzz` (suspend | hibernate | status), for the power group.
  * lid.sh: /etc/elogind/logind.conf.d/50-lfs-pkgusr.conf -- elogind ignores
    the lid and the power/suspend/hibernate/reboot keys; cfg lid's expect=
    checks it.  README: "### Power"; BUILD.md: the hibernation steps.

## 1.14.571 -- builds refuse a broken /dev

  * lfs _dev_nodes_broken/_refuse_broken_dev (null 1,3 zero 1,5 random
    1,8 urandom 1,9): crosschain --run and chroot enter stop with the
    mknod lines and "a reboot puts /dev back".  lfs-helper
    _check_dev_nodes [<dir>] at the start of cmd_build (every build and
    pm-install), exit 2.

## 1.14.570 -- a number is a job count; the build scratch is nobody's

  * lfs _norm_makeflags: "23"/"j23" -> "-j23", else as written;
    _cfg_makeflags is the one reader (env prefix, chroot, build env,
    ~lfs/.bashrc); the session question and `lfs config makeflags` store
    the normalized value.
  * _snapshot_cmd/_snapshot_dirs_cmd skip $LFS/build; a manifest that
    recorded paths under it sheds them on the next run of the step.

## 1.14.569 -- collector decisions: one spelling, the parent decides, a check

  * lfs-helper _canon_dirs: realpath -m inside SNAP_ROOT, one call for a
    whole list (text tidy as the fallback).  _collector_decided <dir>
    <file>: the import file or the map, both sides canonical, the nearest
    decided directory at or above <dir> answers.  choose_collector_group
    asks it for both files; recorded decisions are written canonical.
  * _check_collector_file, run by `import-groups` without --run (exit 1 on
    errors; also needs no root now): malformed lines, group without the
    prefix, one dir under two groups, a dir whose group differs from a
    decided dir above it; warnings for // and /./ and duplicates (also
    through links); a note listing groups with no group line.  --run
    refuses a file with errors.

## 1.14.568 -- a build never outlives its run

  * lfs-helper _build_leftovers/_stop_build_leftovers: a build account's
    (PKGUSR_PREFIX/CFGUSR_PREFIX, or one named) process with no terminal
    (tty_nr 0), not a zombie, whose /proc/PID/root is our / -- TERM, then
    KILL after 3 s.  run_phase_as: swept (all build accounts) before every
    phase; the su pipeline traps INT/TERM/HUP, sweeps the owner after the
    build (interrupted or not), and re-raises the signal.
  * packagemanager and lfs: the same sweep in Python on KeyboardInterrupt
    (subprocess.run kills its child 0.25 s after Ctrl+C, before the bash
    side can clean up).  lfs sweeps every non-root, terminal-less process
    rooted in the tree (never when the tree is /), and the host's lfs user;
    run_as_lfs sweeps the lfs user before and after each cross step.

## 1.14.567 -- a stack's failures outlast Ctrl+C

  * packagemanager: <stack>.failed beside <stack>.done in
    /usr/src/lfs-pkgusr/progress/stacks -- one line per entry that failed
    and has not succeeded since (key, kind, target, time, where: the
    failing packages' log dirs from the install run, or the --only command
    for cfg/check/app).  _stack_fail writes it (with or without -k);
    _stack_mark_done clears the entry.  _STACK_CUR holds the entry the loop
    is on; the top-level KeyboardInterrupt calls _stack_interrupted (what
    failed so far, that a re-run carries on).  `packagemanager errors`
    lists every stack's outstanding failures before the last install run.

## 1.14.566 -- a cut-off download is not the tarball

  * lfs-phases _pp_fetch: downloads to <name>.part (-c resumes it) and
    renames once wget says it is whole -- an interrupted run had left half
    of elogind-257.16.tar.gz under its real name, staged next run with no
    fetch, then "md5sum check failed".  A server that will not resume
    (wget refuses to truncate) starts that file over.  _pp_is_html takes
    the name to judge by.
  * _pp_check_md5: a mismatching file this run did not fetch from the first
    byte (_PP_FRESH) is fetched once more, whole; a wrong store copy is
    replaced when writable.  A mismatch on a fresh download says the
    source itself differs (a GitHub archive generated anew).
  * lfs, blfs, packagemanager and lfs-kernel already used .part.

## 1.14.565 -- job counts follow the machine

  * kernel.conf ships no JOBS (it shipped -j14: the old laptop's 16 threads
    less two).  lfs-kernel's _kernel_jobs: a JOBS you set (kernel.conf,
    kernel.local, environment), else build.env's MAKEFLAGS, else the
    MAKEFLAGS it runs with, else nproc; the tree row names the source and
    the machine's count when they differ.
  * merge-conf <shipped> <yours> [<last-shipped>]: a value of yours still
    exactly as last shipped is our default and follows the new file.
    make install and the chroot refresh keep .shipped/kernel.conf.  No
    record before 1.14.565, so an existing JOBS=-j14 stays until removed.
  * machine.conf [webkitgtk] `jobs = ram/4G` (was 8): packagemanager
    _jobs_from -- MemTotal / size, at most nproc, at least 1.
  * the session's makeflags default is "-j$(nproc)", not the number of the
    machine it was asked on.

## 1.14.564 -- the init that boots decides; pip's records; man hyphens

  * packagemanager: _system_is_systemd(root) -- systemd when /usr/sbin/init
    (or /sbin/init) resolves to systemd, else /run/systemd/system exists.
    One place for the three checks that guessed from systemctl or
    /usr/lib/systemd/system (BLFS fills that with unit files on a SysV
    system too).  The book-mismatch question is not asked when the config
    cannot be written (as a user); it says to answer it once as root.
  * info: pip's accounts read as installed (the dist-info they own, by
    uid: `<dist>-<version>`, pip); p_pkgusr is the tools' owner
    (`lfs-pkgusr-<version>`, tools).  install_mytools records
    `mytools-1`, not a literal "$name-1".
  * Makefile: MANESC -- every "-" in a generated page is "\-" (tool pages
    and guides).  groff printed a bare "-" as U+2010, so a name or option
    copied from a page did not work.

## 1.14.563 -- snapshot restore, tagged messages, the guides as pages

  * snapshot restore --run takes the chroot's own mounts off itself
    (_chroot_unmount, shared with `chroot unmount`), then refuses ANY
    mount left inside the tree (_mounts_below, from mountinfo).  It
    checked dev/proc/sys/run only -- not boot/efi, where `chroot enter`
    binds the machine's ESP: with the rest unmounted, the clear would have
    emptied the EFI partition.  The clear (_clear_tree) uses rm -rf
    --one-file-system and keeps an active swap file (/proc/swaps; the
    kernel refuses to unlink one).  The prompt names the snapshot.
  * Messages on a terminal: ERROR / WARN / NOTE as a coloured tag in place
    of the line's !! / ! / #, the text plain, an indented line starting
    with a command green (as --help already had it), a rule line in the
    tag's colour.  lfs (_tagged), lfs-helper (_tagged, warn/note/die/fail),
    packagemanager (_styled; printInfo no longer blue).  Piped output is
    byte-for-byte what it was.  dry_run_note keeps its plain yellow.
  * Makefile: README.md -> lfs-pkgusr(7) (the overview, BUILD A SYSTEM =
    the quick way), BUILD.md -> lfs-pkgusr-build(7) (step by step), by
    MD2MAN (an awk program in the Makefile: headings, lists, tables, code
    blocks, bold and code spans); every tool page's SEE ALSO points there.

## 1.14.562 -- man pages, the cursor, a feature check the stack fixes

  * Makefile: `make install` writes a man page per tool from its own
    `--help` (MKMAN: NAME from the help's " -- " sentence or argparse's
    description, the help verbatim in .nf, SEE ALSO the other tools);
    uninstall removes them; `make man [MANOUT=]` previews.  A help that
    writes to stderr fails the install.  `info <tool>` falls back to man.
  * lfs-helper --help ran `build-all` and `lfs-helper list` out of
    backticks in its unquoted heredoc (the second one really ran on a
    system with lfs-helper on PATH).  Escaped; the suite checks every
    tool's help for stderr.
  * stacks/mytools/cursor: `cursor [<size>|+|-|reset|theme <name>]` --
    `swaymsg seat * xcursor_theme <theme> <size>`: sway draws the cursor for
    every client using cursor-shape-v1 (GTK4, GTK3 >= 3.24.49, Qt6, foot,
    Chromium/Electron), whatever account runs it; steps through the
    theme's own Xcursor sizes (read from the file's table of contents);
    kept as the one `seat * xcursor_theme` line of ~/.config/sway/config.
  * app launchers pass XCURSOR_SIZE/XCURSOR_THEME on to the account (`su -`
    dropped them) -- for clients that still draw their own cursor.
  * stack: a `book` entry whose expect= fails is rebuilt ONCE by the stack
    (_expect_rebuild_once, `update --reinstall --regenerate`), every entry
    before it being installed by then; a rebuild that still fails is
    remembered against pkg.lst's time (<stack>.expect-rebuilt) and not
    repeated until something else rebuilds it.

## 1.14.561 -- the chroot's tools are recorded as what they are

Three paths copy the tools into a tree: install_helper (every `lfs run`,
gen-chroot-scripts), _refresh_chroot_tools (chroot enter), install-tools.
Only the last two wrote tool-stamps.json, and the refresh only when it had
copied something.  gen-chroot-scripts copied all five; chroot enter found
nothing to copy and wrote nothing; packagemanager compared its running
copies with the old stamps and told the user to sync.
  * _write_tool_stamps merges into the file and writes only on a change;
    install_helper records what it copied; the refresh always reconciles.
  * _build_book_label: generated root and crosschain scripts, and
    cfg_fstab, name the BUILD book (build_version) -- they said `lfs config
    default` ("LFS development") or a typed-in "LFS 12.4".
  * create_service_accounts_from_script: `useradd -D ...` sets defaults --
    it said "creating system user '999'" (conf-shadow) and ran the line,
    which only set the defaults the step sets anyway.  No account was made.
  * build-all says the interrupted-build note once per run (it stood before
    each of the five new steps), and says that a stop while compiling
    installed nothing.

## 1.14.560 -- every "Configuring <package>" of chapter 8 runs

parse_sections starts a section at every anchored heading, so a package
page's "Configuring X" (id conf-x) was its own section: never in the
package's script, and only glibc's three had a step in
CHROOT_CONFIG_STEPS_8.  Dropped without a word, on every system built:
conf-shadow (pwconv/grpconv, useradd -D, subuid -- shadow-pam later ran
pwconv for the missing /etc/shadow, the symptom), conf-sysklogd (no
/etc/syslog.conf: syslogd ran and logged nothing), conf-udev (no hwdb.bin),
conf-e2fsprogs (mke2fs.conf), conf-vim (/etc/vimrc).
  * ch8_conf_steps: every `conf-*` section with commands under a
    ch-system-* page becomes a root step cfg_<id>, after the table's
    (conf-ld stays cfg_ld), in book order.
  * _drop_interactive: a block whose one command is passwd, vim, vi,
    tzselect, less, more or man is not run (passwd root, vim -c
    ':options'); the generator says which.
  * _keep_existing: `cat > /file << "EOF"` in those steps writes only
    where nothing is -- a restored /etc/vimrc is kept when the step runs
    on a tree whose backup came first.
  * OPEN: cfg_rcsite builds its file block (_auto_file_block) and then
    writes the script from the section's commands, which are empty -- the
    block never reaches the script.  lfs-bootscripts installs rc.site, so
    nothing is missing; left as it was.

## 1.14.559 -- fcron runs the system table it was given

On the machine fcron had run nothing since Nov 27: systab.orig carried the
four run-parts lines, but no compiled `systab` existed -- fcrontab could
not write into /var/spool/fcron (p_blfs-bootscripts:nimgnu_cron 775), and
fcron ignored /etc/fcron.conf (p_fcron 640, "must be owned by root:fcron").
fcron-periodic loaded the table only the time it wrote it, and its expect=
checked run-parts alone, so no stack run ever came back to it.
  * fcron-periodic.sh: 0. the owners fcron checks -- fcron.conf/allow/deny
    root:fcron 640 (a valid 644 is kept), the spool fcron:fcron 770; 4.
    the table LOADED whenever neither systab nor new.systab is in the
    spool (fcrontab -z -u systab), its errors shown when it fails.
    FCRON_ROOT/FCRON_USER/FCRON_GROUP for the suite.
  * services.stack: expect= adds the spool's and fcron.conf's owners and
    a compiled table, so the next stack run repairs a system like this.

## 1.14.558 -- setup-system in the chroot: the main user, the passwords (lfs-backup 1.3.17)

From the reinstall onto nvme0n1p6:
  * lfs-backup main_user() read PKGUSR_SYS_MAIN_USER, profile.d,
    packagemanager.conf, desktop-user -- none exists in the chroot before
    step 5 (install-tools writes packagemanager.conf; setup-system skips
    it).  lfs-helper reads LFS_MAIN_USER, the session's answer exported
    into the chroot.  lfs-backup now reads it too (only with no
    LFS_BACKUP_ROOT: another tree has its own).
  * restore: with no main user, every [user] file waits ("waiting for
    the main user") -- the home's did, /srv/git went to `install -o ''`.
  * _has_password (passwd -S: P usable, L locked, NP none; the suite's
    ETC by pattern): init-accounts, setup-system's step 2 and the end of
    build-all read the shadow field by pattern, so n76310 was made and
    never asked for a password.  Step 2 is now done only when root AND
    the main user can log in.
  * `: > "$f" 2>/dev/null` opens $f before stderr goes away: cfg_fstab
    printed "line 7429: .../.pkgusr-setid.requests: No such file".  All
    33 such writes now put 2>/dev/null first.
  * the end of build-all names setup-system for the passwords (its step
    2), init-accounts --force as the one-off.

## 1.14.557 -- the build device is never the running system's

The reinstall builds FROM the running system (root nvme0n1p7) onto
nvme0n1p6, and the running system's config.json came from the machine
that built it -- lfs_device may name nvme0n1p7.  `session` does not re-ask
saved answers, the path check passes /mnt/lfs, and `mount nvme0n1p7
/mnt/lfs` succeeds (a second mount of the running root): the build, and
`restart --run`, would have worked in the running system.
  * session --run: _refuse_device_in_use for lfs_device and
    lfs_home_device -- a device mounted anywhere but the tree is refused
    before it is mounted, with the `lfs config` that fixes it; the dry
    run warns.
  * require_lfs_for_root (the single door): a tree whose filesystem is
    the one on / (same major:minor in /proc/self/mountinfo: a second
    mount, a bind) is refused.
  * setup-system -h: fstab is `m` now (the backup's other mounts, the
    data partition, into the live one), not "keep the live one".

## 1.14.556 -- a data partition survives a reinstall (lfs-backup 1.3.16)

The machine keeps Git and bin on nvme0n1p8: mounted on /mnt/data, its Data
bound onto ~/Data, and ~/bin -> Data/bin/, ~/Git -> Data/Git/ in the home.
lfs-backup took files only: a link was read through or left behind, and
no mount point was made, so the fstab lines merge brought back failed at
boot.
  * `links [~/dir]` in [user]/[root]: every symbolic link there, kept as a
    link (manifest: was_link_to "@target", no file).  Resolved after every
    other line: a link a section reads through (~/.vim) is taken there, as
    files.  restore makes a link where nothing is; the same link is
    identical; anything else there is left alone and said (no .new).
    backup.conf: [user:links] `links ~`.  uncovered shows links too (not
    the application accounts': the tools make those).
  * make_mountpoints: after merge, and after a restore --run, each mount
    point /etc/fstab names that is missing is made -- one level, owned like
    its parent (~/Data the user's); one whose parent is not there waits;
    nothing under /proc, /sys, /dev.
  * the launcher writers (packagemanager _write_launcher, the menu entry,
    the icon; lfs-helper's app-user install) made ~/bin and ~/.local/share
    with mkdir -p as root: the machine's ~/.local is root's.  Now each
    level below the home is the user's, a root-made one is given back, and
    nothing is written through a link to what is not there (~/bin ->
    Data/bin/ in the chroot, the partition not mounted): a warning, the
    menu entry still written, the launcher the next run with it mounted.

## 1.14.555 -- lfs-backup takes what you made without naming it (lfs-backup 1.3.15)

restored_light.vim was not on the new system: backup.conf named
restored.vim, the file beside it was never in the archive.  The app data
was named per program (wkview, browser-*, claws-mail), so the next one
(Signal) would have stayed behind the same way.  No names now:
  * `unclaimed <dir>...` in a [system] section: every file root owns
    there that no package installed.  lfs-helper decides it (`lfs-helper
    unclaimed`): both registries (manifests, pkg.lst), the never-claim
    list, and what a tool regenerates (icon/font/mime caches, pyc,
    modules, /usr/src, the tools' own /usr/bin and /usr/share/lfs).
    backup.conf: [system:yours] `unclaimed /usr /opt`.
  * [app] `~`: an application account's whole home, no link followed
    (~/Shared, the skel .bash_profile).  One unit per program directory
    (~/.config/X, ~/.local/share/X, top-level entries), so a program used
    on the new system leaves only its own directory alone.  `!~/.cache/*`
    for every home.  backup.conf: [app:homes] replaces [app:logins] and
    [app:mail].
  * a file two sections name is taken once, by the first.
  * `lfs-backup uncovered`: what the config leaves behind -- every home,
    and root's /etc files no package installed -- to read on the old
    system before a reinstall.
  * setup-system restores [yours] with [init], after a clean step 7
    (`_SS_AFTER_BUILD`, one place): a root file in /usr before the build
    is in the way of a package installing the same path.
  * lfs-helper: never_claim_list double-prefixed nine entries under
    LFS_SNAP_ROOT (the loader adds the root once).
YouTube/Gemini: their cookies (~/.local/share/wkview) were in the 1.14.505
archive.  A profile opened on the new system before the restore is "IN USE
HERE, left alone" (restore says so); bard's go to gemini only with
`--account bard=gemini`.

## 1.14.554 -- the end of an update in plain words

"nothing was left behind: every soname is provided, every module is for the
python and perl installed" was the checks' own vocabulary.  The check runs
after any update, over the whole system: libraries a program links that are
gone (an old soname), and modules in an older python3.X / perl5 5.X
directory.  It now says:
    nothing left behind:
      every program still finds the libraries it needs
      no Python or Perl modules are left over from an older Python or Perl
"results: packagemanager errors     logs: ..." (end of install and update)
is now "what failed, if anything:  packagemanager errors     logs: ...".
Also closed: WebKitWebDriver (installed, 2.54.4 regenerated since 1.14.498)
and the one-off dhcpcd warning -- NEXT-TASK keeps only the agetty check.

## 1.14.553 -- a quiet chroot refresh is quiet

The machine's run of 1.14.552: 896 PASS / 0 FAIL, and the only lines
besides the results were four "    BLFS default book      -> 13.1-systemd
(the host's)".  _copy_blfs_books(lfs, quiet) honoured quiet for the book
count and not for the default it hands the tree, so every quiet chroot
refresh (run, chroot enter, sync-tools) printed it -- in the suite and on
the machine alike.  The sandbox has no chosen book, so it never showed
here; with a host config.json set it printed the same four lines.  Now
`if not quiet`.  The output block also checks it: a quiet refresh with the
host's book chosen says nothing and still sets the tree's default.

## 1.14.552 -- the suite's output is its results

A full run printed ~70 lines between the results.  All fixed where they
came from; the run now prints the banner, the results and the final count.

- **Lifted functions missing their helpers.**  Plain soft/note/detail/hint
  in the preamble (lfs-helper's without colour; soft runs the command and
  swallows a failure, as a build does).  `_lift_install_dir_rules`: seven
  blocks lifted is_install_dir and friends four or six evals at a time and
  each missed a different piece (is_never_adopt, pkgusr_roots, WRAPPERS) --
  a missing rule read as "no", so they tested less than the tool does; now
  all of it, with lfs-helper's defaults.  `_lift_never_claim_rules`: four
  blocks lacked the _NEVER_CLAIM array, so never_claim_list ran only
  halfway; with the array it reached ETC and STATE, which get defaults.
  pkg_owner_name gets pkgusr_prefix_for (no prefix), _pp_fetch a
  _pp_is_html stub, _esp_name_bad the real _esp_dir_is_ours.
- **A check that never checked:** the info label test read `$_pd` one line
  before setting it ("_pd: unbound variable"), so "the why label pads a
  colour code" was never looked at.  Now set first, with _info_row.
- **Backticks in double-quoted messages ran commands:** "`user setup` is
  registered" printed "user: command not found" and "PASS   is registered";
  two failure texts would have run `blfs books` and `bash -e` (which waits
  on stdin).  Quoted; a new block (the suite's output is its results) finds
  any that come back.
- **The tools' own reports from inside checks** (machine.conf merges,
  reclaim, disown, "libaom builds with cmake", resolv.conf, book refusal,
  file tracking, an ambiguous section, a stale tree): the python tests wrap
  the call in `_quiet()`/`quiet()` (redirect, scoped to that call); the bash
  one sends it to /dev/null.  A test that checks such output still captures
  it itself (PYNONE).
- Two interim counts gone ("PASS: 0   FAIL: 0" after 14 passes, read from
  a counter nothing updates), and the one block that printed its own
  "== fix-home ... ==" header.
- Selections: only top-level `x="$(dirname ...)"` lines are hoisted; an
  indented one inside a loop made every selection past it start with
  "_up: unbound variable".

## 1.14.551 -- without overlayfs, make check copies /etc, /root and /run

The machine has no overlayfs: "(make check runs on the system read-only
(no overlayfs ...))", 885 PASS / 55 FAIL.  Every FAIL was a check that
makes a test account (useradd/groupadd write /etc) or writes root's home:
the lease, handover, pm-install, accounts.sh, demosvc, reclaim, disown and
shared-hub blocks.  Nothing was wrong with the tools.

- In the fallback, /etc, /root and /run are copied whole (cp -a, only up
  to 256 MB each) into the sandbox's tmpfs and bound over the real ones;
  /var/tmp is a fresh tmpfs; everything else stays read-only.  The banner
  says "copies of /etc, /root and /run, the rest read-only (no overlayfs)".
- LFS_TEST_NO_OVERLAY=1 forces the fallback on a machine that has
  overlayfs.  Forced here: 895 / 0.  A probe in the fallback wrote /etc,
  ran useradd and wrote /var/tmp; /usr, /home and / refused (EROFS);
  outside, nothing of it was there.  (The sandbox's own /root is over the
  limit and stayed read-only; the suite passed anyway.)
- The isolation check accepts /etc on tmpfs (the copy).
- Overlayfs itself is a kernel module away: `lfs-kernel config set
  OVERLAY_FS=m` and a kernel build -- suggested, not done.

## 1.14.550 -- make check runs on a copy of the system

"please recheck the make check command so nothing bad can happen!"  Two
releases in a row found a check that touched the real system (the real
`setup --run --yes`, the real _allow_su_via_pam).  Auditing 900 checks for
the next one is no guarantee, so the suite now cannot reach the system:

- **It re-executes itself under `unshare --mount --uts --ipc --net --pid
  --fork --mount-proc --kill-child`** (LFS_TEST_SANDBOX=<dir> marks the
  inner run; a subset script inherits it).
- **Mounts** (_sandbox_enter): every mount outside /proc, /sys, /dev, /tmp
  is bound read-only to a handle first, then covered parents-first with an
  overlay whose upper is a tmpfs (redirect_dir=on where the kernel has it).
  The root mount is not covered whole: its top-level directories are, and /
  goes read-only -- a new /sources is refused.  Without overlayfs (probed
  once) each is a read-only bind instead; a mount that cannot be bound is
  hidden under an empty tmpfs.  /tmp stays the real scratch (bound to
  itself first when it is not a mount, so / going read-only spares it).
  Sockets and FIFOs under /run are deleted from the view: they lead to real
  daemons (init's initctl, the system bus).
- **Kernel switches:** every mount under /sys read-only, /proc/sys
  read-only, /proc/sysrq-trigger is /dev/null.
- **/dev** is a tmpfs with null, zero, full, random, urandom, tty, ptmx,
  pts, shm and the fd links -- no disks, rtc, rfkill, consoles, input.
- **pid:** the suite is pid 1; it sees and signals only its own processes,
  and a reboot() ends the namespace.  pid 1 ignores signals it has no
  handler for: `trap 'exit 130' INT TERM` keeps Ctrl-C working (checked
  through a pty: ends at once, $T cleaned).
- **net:** loopback only (`ip link set lo up` where ip exists).
- Root is still required (1.14.549).  No unshare / no namespaces: it stops
  and says so.
- Hermetic git: GIT_CONFIG_NOSYSTEM=1, GIT_CONFIG_GLOBAL=$T/gitconfig (a
  file: lfs-phases writes safe.directory with --global).  Five git checks
  failed in the namespace -- the sandbox's commit signing goes through a
  helper on localhost -- and a user's commit.gpgsign would do the same.
- /dev/pts is a devpts of its own (newinstance, ptmxmode=0666) with
  /dev/ptmx -> pts/ptmx: a bound /dev/ptmx finds no "pts" beside it, and
  script(1) failed ("failed to create pseudo-terminal").
- Checked: a probe inside wrote /etc, /usr, /home, ran useradd, tried
  mkdir /zz-top (EROFS), /sys (EROFS), the network (no route); outside, none
  of it was there.  A full run with a filesystem listing (path, mtime,
  size, mode, owner of everything outside /tmp) before and after: nothing
  of the suite's changed -- 324,000 entries, only the agent's own cache in
  /root/.claude and the edited source tree differed.
- **What the old suite did to the system** (1.14.549 run unisolated as root,
  same listing): re-sorted /etc/passwd and /etc/group by id (lfs-helper
  sort-users --run on the real files) and left /etc/passwd.bak and
  /etc/group.bak holding the test account p_dmy7; created and removed test
  accounts (passwd-, shadow-, subuid rotated); appended safe.directory
  /tmp/lfstest.* lines to root's ~/.gitconfig (332 in the sandbox) and
  "chmod 4755 /tmp/lfstest.*/wrap/suid" lines to
  /root/.pkgusr-setid.requests (164); made /usr/src/pkgusr/p_root (run-all
  logs, a .pkgusr-clean-pending) with no such account; refreshed the BLFS
  book cache and ld.so.cache.  Nothing broken, all of it leftovers: the
  user got the commands to find and remove them on the machine.
- Mounts are read with their type: an autofs mount is hidden, not bound
  (binding would trigger it).
- agetty: the question was whether to let it watch the network with an
  /etc/issue showing the address (\4).  Answer given: no -- with --noclear
  on tty1 every address change prints the prompt again, which is the thing
  being removed; --noissue.

## 1.14.549 -- make check refuses to run as a user; the second login prompt explained

- **make check as n76310: 870 PASS / 30 FAIL.**  Every FAIL was a check
  that needs root (chown, throwaway accounts, dropping to nobody,
  image_to_text refusing the desktop user).  The suite was written for root
  and the earlier machine runs were root's.  It now stops at once when not
  root, says so, and gives `su -c 'make check'` (exit 2).
- **The quiet-setup check called the real _allow_su_via_pam** (1.14.547's
  block): as root it would have edited /etc/pam.d/su_u_user; as the user it
  warned "Permission denied", which is how it showed.  Stubbed; checked
  with a PAM file present (unchanged).
- **tty1's second login prompt -- found.**  util-linux 2.42.2, no
  /etc/issue.  agetty 2.42 always opens a netlink socket (link + IPv4/IPv6
  address groups; 2.41 only did with \4/\6 in the issue), wakes on any
  network event at the prompt, re-reads the issue, and reprints when the
  text "changed" -- and with no issue file both texts are NULL, which
  issue_is_changed() counts as changed.  dhcpcd -b gets its address after
  the prompt is up.  tty2-6 clear before the reprint (invisible); tty1 has
  --noclear, so the prompt appears again below.  The fix keeps no issue
  file: `--noissue` on the agetty lines.  With -i agetty returns from
  eval_issue_file before the netlink setup, so it never listens.  No tool
  manages /etc/inittab (lfs-backup carries it); the user edits it.
  Check: `ip addr add 192.0.2.1/32 dev lo; ip addr del 192.0.2.1/32 dev lo`
  from another tty makes tty1 print the prompt again; with --noissue not.
- dhcpcd "already running": `network restart` printed nothing this time.

## 1.14.548 -- make check no longer waits at a terminal

"the make check is stuck here since more than an hour" -- right after "lfs
asks packagemanager what the new system needs downloaded".

- **The hang.**  The next check runs `$(packagemanager bootstrap --sources)`.
  main() calls _warn_init_mismatch: a systemd book on a SysV system asks
  "Keep using this book, and stop this warning?" when stdin is a terminal.
  The question went to stdout -- into the capture -- and input() waited for
  an answer nobody had been asked.  The sandbox runs with stdin /dev/null,
  so it never asked there.  Reproduced in the sandbox under a pty.
- **packagemanager:** the question needs BOTH stdin and stdout to be a
  terminal (as first_run_setup already did).  It also stops `lfs
  get-sources`, which captures the same command, from waiting.
- **The suite:** `exec </dev/null` in the preamble -- it never reads the
  terminal; a test that needs one makes one with script -qec.
- **The test after it ran the real `setup --run --yes`.**  Where the modules
  were installed it went on to stages 3-6 (blfs fetch, make-ca, the
  certificates) as whoever ran make check.  Now the machine's state is read,
  the modules read as missing, and pip, wget, install and stages 3-6 are
  stubs that only say they were reached; the SKIP branch is gone.
- **NO_COLOR=1 in the suite.**  Run under a pty, one more FAIL: "the
  update report or the svn rule is wrong".  The report test's python wrote
  to the terminal, so packagemanager coloured its report and the exact-line
  assertions met escape codes.  That was the machine's 1064 as well (1.14.547
  blamed the relayed `lfs update`; its stub stays, harmless).
- Tests: the mismatch question with stdout captured / at a terminal; the
  whole suite run under a pty whose input never ends.

## 1.14.547 -- make check on the machine: 48 FAIL, every one accounted for

The machine read 875 PASS / 48 FAIL; the sandbox 893 / 0.  Nearly all were
the machine leaking into the suite -- tests reading the real system where
they meant their own tree -- and three were real faults in the tools.

- **The session leaked in (28, lfs-backup).**  PKGUSR_SYS_*, SHARED_*,
  UMPV_SOCKET_DIR, LFS_DESKTOP_USER, LFS_HOME_USER from the login profile.
  The preamble unsets them.
- **A launcher in a pipe, from a terminal** (tool fix).  `[ -t 0 ] && [ -t 1 ]`
  sent `launcher | x` through script(1), which copies the terminal into its
  pty: a stray byte (a NUL in the test) came out with the program's text.
  `[ -t 0 ]` alone now decides `exec su` -- su asks on stdin, stdout is not
  its business.  `image_to_text | wl-copy` no longer needs the pty either.
  Launchers are rewritten on the next app-users run (stale template).
- **LFS_STORE is the only place looked** (tool fix, packagemanager).  With
  it set, _shared_lfs_config still fell through to /usr/share/lfs/config.json
  -- the machine's pkgusr_prefix p_ turned the disown test's `bin` into
  p_bin (5 FAIL).  lfs reads its config from $LFS_STORE alone; so does
  packagemanager now.  The test sets LFS_STORE to an empty store.
- **NET_WIFI_SVCDIR is taken as given** (tool fix, net-wifi.sh).  A dir that
  did not exist fell back to /usr/lib/services: the machine's wpa script
  (wpa_supplicant-<profile>.conf directly in /etc/sysconfig) was read into
  the test's tree.  Both test runs name their own dir.
- **The rest, test isolation:** `blfs versions` answered on the machine
  (libdrm_intel became "the module of libdrm"; libtiff-4 the page `tiff`):
  `blfs() { :; }` in two report harnesses.  cargo-cbuild exists there:
  the case uses cargo-cnowhere.  The shipped stacks/ beside packagemanager
  held a satisfied wlroots line: the alternatives test loads a copy with no
  stacks/.  The update report relayed the real `lfs update`: stubbed.  The
  missing-lfs test mocks os.access too (/usr/bin/lfs exists).  LFS builds
  util-linux without runuser and setpriv: the read-only-configure test
  drops to nobody with python.
- **Two files the zip no longer has** are in the repo (unzip does not
  delete): packagemanager_install, stacks/modules-off.sh.  The FAIL text
  says `git rm` now.
- **GNU grep 3.8+ warns** "stray \ before -" and "stray \ before \"":
  lfs-helper (MAKEFLAGS -j), lfs-kernel (-headers) and nine test greps use
  `-e` now.  The sandbox's grep does not warn; the machine's does.
- **Subset runs:** $T is 755 from the preamble (a block run alone missed
  the chmod an earlier block made; three blocks failed in `--from`);
  `rm -rf "${_fh:-}"`.
- **app-users says only what changed.**  Every run printed each account's
  chmod, usermods and groups -- 21 accounts.  Each setup step now runs only
  where it differs (home 0700, group joins, the shared dir, the hub);
  _ACTIVITY counts changes (_run, _changed()) and warnings; `user setup
  --quiet` / `user launcher --quiet` (_quiet_unless_changed) show an
  account's output only on a change, a warning or a failure.  app-users.sh
  uses both and ends with one line: "N account(s) and their launchers
  checked".
- "2 entries ... keep their done marks" (was "keep its done mark").
- git-nimbin: `icon=git` -- the icon is looked up by the launcher name.
- **Not changed -- tty1's second login prompt.**  /run/agetty.reload is
  made by agetty itself (O_CREAT on first wait), never touched after: not
  the trigger.  agetty also wakes on network events and re-reads
  /etc/issue; it reprints when the text changed -- and a MISSING issue
  file counts as changed (agetty_issue_is_changed wants both texts).
  dhcpcd -b gets the address after the prompt; with --noclear the reprint
  lands below the first.  Suggested: a static /etc/issue (no \4 \6 \t \d
  \U); asked for `cat -A /etc/issue; agetty --version`.
- Still open: the "command not found" / "unbound variable" noise of
  sliced functions in the suite (pkgusr_roots, is_never_adopt, WRAPPERS,
  _NEVER_CLAIM, ...): harmless, every check passes, but it is noise.

## 1.14.546 -- no claws-mail calendar; the sway hint reads includes

- "i dont need claws-mail calender": apps.stack's claws-mail always
  configures --disable-vcalendar-plugin (no libical test, no waiting for
  bug 4942's release).  NEXT-TASK item gone.
- Item 4 of "What to do next" (exec xdg-runtime-share in the sway config):
  every app-users run printed "add exec xdg-runtime-share to
  ~/.config/sway/config" while every account opened its windows -- the
  grep read only that file.  sway_runs_share (app-users.sh): the config
  and the files it `include`s (~, $HOME, $XDG_CONFIG_HOME, relative to the
  config dir, globs), `exec xdg-runtime-share`, or `exec audio-start
  pipewire|pulse` / bare audio-start with AUDIO=pipewire|pulse (audio-start
  runs xdg-runtime-share).  The hint only when none.
- Not changed: the "dhcpcd is already running" WARN on a network restart
  (item 3) -- no log of it; asked rather than guessed.

## 1.14.545 -- services.stack split: base.stack

- The user chose "Split: services keeps only the boot services, and the
  rest moves to a new stack, base".
- base.stack (new): mytools, bash-completion, shell-env, btrfs-progs,
  exfatprogs, dosfstools, efibootmgr, ntfs-3g, linux-pam, shadow-pam,
  app-users -- the same lines and comments, in the same order.
  services.stack: acpid, power, fcron, fcron-periodic, bluez,
  blfs-bootscripts, bootscripts, mountpoints, lid, leds, syswatch.
  system.stack: `include base` right before `include services` (syswatch
  and the lid switch use mytools).  The Makefile installs stacks/* by
  glob: base.stack arrives with make install.
- _stack_take_moved(path, entries, donekeys), called where a stack run
  loads its done set: a key this stack lacks, found in another stack's
  .done whose stack file no longer declares it, moves here with its
  .cfgsum line; an umbrella (system.stack) does not take what it only
  includes.  So base's first run on the machine plans nothing new.
- Every hint naming a moved entry says `stack base --only ...` (app-users,
  mytools, shell-env, shadow-pam, linux-pam): packagemanager, lfs-helper,
  lfs-backup (1.3.14), syswatch.sh, sway-session.sh, shadow-pam.sh,
  mytools.sh, README, BUILD.md; comments in apps.stack, kernel.conf,
  avoid.stack.  Tests: the moved-entry checks read base.stack; new block.
- If the machine's services.stack was edited by hand, make install parks
  the new one as .new and base.stack's entries would also be in the old
  services.stack: told to check.

## 1.14.544 -- the open tasks; umpv only for the accounts that name it

"ok, move to the open tasks now" (NEXT-TASK's list):
- shadow's login.defs: blfs `_keep_first_backup` -- `install|cp F F.orig`
  in a configure becomes `{ [ -e F.orig ] || ...; }`: the pristine copy
  is taken once.
- the too-old dependency: `_python_deps_first(plan, why)` after the walk.
  An installed dependency that is behind the book, a python distribution
  (its pkg.lst has site-packages/*.dist-info), and REQUIRED by a package
  this plan builds (the walk's recorded parent, `why`) is updated right
  before that package.  C libraries, recommended deps and modules nobody
  in the plan needs stay "NOT touched" (the gparted rule).
- MIT-Kerberos: `_comment_transcripts` (a bare `<prog>` line followed by
  `<prog>: ...` lines -- typed INTO the program) and
  `_comment_reader_values` (a configure command, continuations and
  here-document included, holding a __PLACEHOLDER__ from the book's
  replaceable markup; python dunders excepted).  Whole-book diff, both
  books (svn, 13.1-systemd), old vs new generator: 16 pages each changed --
  BIND, Fluxbox, GPM, GTK-3, GTK-4 (their configure wrote
  ~/.config/gtk-*/settings.ini with "__Adwaita__" into the package user's
  home), MIT-Kerberos, NFS-Utils, NetworkManager, Postfix,
  Power-profiles-daemon, Shadow, Tripwire, fop, mailx, sddm,
  wpa_supplicant; every changed script passes bash -n.  SCRIPT_VERSION 24
  (cached scripts regenerate; local ones in package homes do not).
- poppler's cd rule: already done in 1.14.519 -- dropped from the list.
- services.stack rename/split: needs a name -- asked.
- "also limit the access to umpv to some accounts like youtube, the doku
  (ard, zdf) and mpv": access kind `umpv` (_ACCESS_KINDS, app-users.sh's
  share check; not in `full`), group <pfx>_share-umpv (main + those
  accounts; _join_xdg_runtime_group, _leave_session_groups, purge).  The
  umpv directory is that group's (xdg-runtime-share, profile.d), and the
  profile exports UMPV_SOCKET_DIR only to its members; the launcher no
  longer passes it (1.14.543 did, to every account).  youtube, dokus
  (arte, ard, zdf) and mpv (orchester, lieder, umpv) have share=...,umpv.

## 1.14.543 -- one umpv socket for every account

- "each new click opens a new video instead of opening it after the first
  one" -> "all shared-users shall by default share the same umpv socket as
  the default user".  umpv (mpv >= 0.40) takes UMPV_SOCKET_DIR first, then
  XDG_RUNTIME_DIR (each account's own /tmp/runtime-<acct>), and queues with
  append-play.  mpv fchmods its IPC socket 0600 before bind.
- app-users.sh writes all three, with the session pieces:
  * xdg-runtime-share: mkdir $d/umpv, group <pfx>_xdg-runtime, 2770
    (setgid: sockets get the group; no sticky, so a stale socket of
    another account can be replaced by the next mpv).
  * /etc/profile.d/xdg-runtime-share.sh: MAIN makes the same directory and
    exports UMPV_SOCKET_DIR; a member of the group (a shared account) finds
    it under /run/user/<uid>, /tmp/xdg-<main>, /tmp/xdg-<uid>.
  * /etc/mpv/scripts/umpv-shared.lua: when input-ipc-server is exactly
    $UMPV_SOCKET_DIR/.umpv, chmod g+rw once it exists (retries 50 x 0.1 s).
    Checked with lupa against a stubbed mp API.
  --check needs all three (old installs re-run).  The launcher template
  passes UMPV_SOCKET_DIR=$_rt/umpv beside WAYLAND_DISPLAY.
- Trade-off, told: mpv's IPC takes any command (`run`, `subprocess`), so
  every account in the group can make the player's owner run programs.
- To apply: make install; packagemanager stack services --only app-users
  --run (writes the pieces, rewrites the launchers); log in again.

## 1.14.542 -- the video sites hand links to umpv

- The browser's own chat found it: u_youtube had no
  ~/.config/browser-mini/config (the config path follows the binary's id,
  not --app-id), so `player` was unset and media mode off.  `--player CMD`
  sets the player AND starts in media mode; absolute path, since the
  account's PATH is its own.  sway.stack: youtube, arte, ard, zdf get
  `--player /usr/bin/umpv` -- declared in the stack line, nothing per
  account to lose (the user had asked about backing up the config;
  [app:logins] does carry ~/.config/browser-mini of each account, there
  was just none).  umpv runs as the site's account: its own player, not
  u_mpv's (the "join the one player" edge is still only offered).
  Browser 4.53.0 adds a `media_mode` config key; not needed for the flag.

## 1.14.541 -- the sweep writes the renamed launcher; umpv from the browser (open)

- "i cannot find my own git anymore in my applications": `stack apps`
  ran app-users.sh (APP_USERS_ONLY=signal), its --hiding sweep removed
  ~/bin/git -- and git-nimbin, declared in sway.stack, was written by
  nothing (sway.stack had not run since the rename).
  _write_renamed_launchers(acct, run): after removing a hiding launcher,
  every launcher _app_entries_all() declares for that account and that
  _app_launcher_missing reports is written (cmd_user_launcher), whichever
  stack has the line.  On the machine ~/bin/git is gone already: told
  `packagemanager stack sway --run` (the plan re-runs an app entry whose
  launcher is missing, 1.14.534).
- Browser -> umpv ("click on a link to pip it into umpv ... not working
  anymore").  Read the Browser repo (web): media_spawn() parses `player`
  with g_shell_parse_argv, appends the URL, g_spawn_async with
  G_SPAWN_SEARCH_PATH, stdout/stderr to /dev/null, the browser's own
  environment.  So it runs `umpv` AS u_browser: PATH from skel-u_xdg
  (/usr/lib/pkgusr:/bin:/usr/bin:/sbin:/usr/sbin, ~/bin if present),
  XDG_RUNTIME_DIR /tmp/runtime-u_browser -- its own umpv socket, its own
  mpv, NOT the u_mpv player (1.14.516); an app account cannot su to
  another.  Asked for the output of the same call as u_browser.  If links
  should join the one u_mpv player: a declared edge (u_browser in group
  u_mpv -> su_u_user lets it su; a launcher ~u_browser/bin/umpv) -- not
  built yet.

## 1.14.540 -- a configure may write its own read-only file (cups)

- cups 2.4.19 failed in configure: `install_Cups-2.4.19: line 91:
  /etc/pam.d/cups: Permission denied`.  The file was p_cups's own, 0444 --
  CUPS installs its data r--r--r-- -- and the page's `cat >` rewrites it,
  which root may do and p_cups may not.  The report said "could not write
  into a directory owned by another package ... fix-perms", and showed the
  parent as "what matters": both wrong.
- lfs-phases: _pp_phase_configure calls _pp_own_readonly_open -- every
  absolute `>`/`>>` target in `declare -f configure_pkg` that is ours
  (-O), a plain file and not writable gets u+w; an EXIT trap
  (_pp_own_readonly_close) puts each mode back, failed or not (each phase
  is its own process under set -e).  NOT in the root lease: tried first,
  but in phase `all` the lease runs before make install, which recreates
  the file 0444 -- only the configure phase can open it.
- lfs-helper: the path report says "(p_x's own, but read-only -- this is
  what matters)" instead of the parent line for such a file; the failure
  hint names the read-only file instead of fix-perms.
- Test: as nobody (runuser) when the suite runs as root.

## 1.14.539 -- Signal: cups for libcups.so.2; no second download

- The first `stack apps --run` (13:50): gnupg2 and nss were already
  installed; u_signal made; Signal 8.37.0 fetched (138M), signature good;
  then "libcups.so.2  book: cups" -- Electron links it.  Also: the git
  sweep removed ~/bin/git and its menu entry and icon, as meant; and
  "~/bin/signal exists and was not written by these tools -- left alone"
  (the user's own, from before: told to look and rm it).
- apps.stack: `book cups` with gnupg2 and nss before the step.  avoid.stack
  keeps `avoid cups` with "NAMES it" in its comment (the clash test's
  excuse, as libreoffice).  cupsd never starts: blfs comments the page's
  `make install-cups`, bootscripts.conf has no cups line.
- signal-appimage.sh: an installed AppImage is not fetched again -- only
  libs_missing runs on it (the run that stopped at libcups would otherwise
  download 138 MB once more).  Remove the file to fetch anew.

## 1.14.538 -- Signal Desktop as u_signal, from Signal's AppImage

- "i somehow need a shared user for the signal web (think using
  browser-mini should be enough...)".  Signal has no web version (the
  Chrome app ended 2017).  Asked: Signal Desktop prebuilt or Flare; the
  answer was signal.org/download/linux, then "maybe we can somehow make
  use oif the app image".
- apps.stack: `book gnupg2`, `book nss`, `app signal share=display,audio,
  camera dir=yes run="env APPIMAGE_EXTRACT_AND_RUN=1
  ~/signal/signal-desktop.AppImage --ozone-platform=wayland"`, then
  `cfg signal-appimage` (stacks/signal-appimage.sh): fetch the AppImage,
  .gpg and appimage.asc; verify in a scratch GNUPGHOME, VALIDSIG must
  carry the pinned 4B16B7232DFAA439AD791002EF9F501F13EED94C (signing or
  primary); --appimage-extract once, ldd its ELF programs, name what is
  missing with its book (book_of); install into ~u_signal/signal/, owned
  by the account so Signal's updater can replace it.  --check: there,
  executable, the account's.  Account from the user-prefix like
  app-users.sh.
- No FUSE 2 (the AppImage dlopens libfuse.so.2; BLFS has fuse3):
  APPIMAGE_EXTRACT_AND_RUN=1 unpacks at each start, cleans up at quit, and
  is inherited by the updater's relaunch.  NOT VERIFIED on the machine:
  that the updater works in extract-and-run mode, and where the runtime
  unpacks (/tmp, maybe TMPDIR).
- avoid.stack: nss no longer avoided (Electron links libnss3); poppler
  keeps ENABLE_NSS3=OFF.  Tests: poppler-children loop without nss; the
  thin-probe check accepts ` --check`; accounts + signal, LAUNCHERS 30.
- Also asked: the agetty diagnostics came back without output.

## 1.14.537 -- lfs-kernel in colour and columns

- "im still not a fan of the layout of the output! maybe color!" with the
  plan: a 2000-column `then set` line, `# newest stable` before it, the
  `# kernel X -> ESP` line repeating the plan.  lfs-kernel gets the
  packagemanager colours (C_T title blue, C_N names cyan, C_OK green, C_W
  yellow, C_E red, C_D dim; only with -t 1 and no NO_COLOR) and helpers
  _title/_row/_more/_warn/_cmd/_wrapw/_row_list: label column 10, notes dim
  in parentheses.  The header (settings, ESP) uses _row; the kernel.local
  note _warn + _cmd.  The plan: version with _VER_WHY (kernel.org /
  /sources / kernel.conf / given here -- no line before the plan), tree,
  config, symbols PER GROUP (yours, then CONFIG_SET_<X> as x-y) wrapped at
  50, installs, firmware list wrapped, headers, also; REPLACES in yellow;
  the commands green.  --run: `_title "Building linux X"`, tree, installs.
  kernel.conf diff: + green, - red, changes yellow, wrapped on what is seen.
- Test re-anchored: "firmware code before the build" now finds the plan
  marker comment instead of the old `echo "# kernel $VERSION -> $ESP`.

## 1.14.536 -- git-nimbin; lfs-kernel names its settings, kernel.conf changes as a diff

- "we will call git git-nimbin (not mygit!)": sway.stack name=git-nimbin
  (`git nimbin` reaches it too: git runs git-<word> from PATH).
- `lfs-kernel enable bluetooth-mtk` output "is hard to read": _conf_set_var
  printed the whole new value (FIRMWARE_BUILTIN, 200 columns, for one
  pattern out).  Now _conf_said: "kernel.conf changed (the old one: bak)",
  then per KEY the _words_diff -- `SYM y -> m`, `+ new`, `- gone`, `old ->
  new` for one-word values -- wrapped at 72; an optional note.  No write,
  no backup, no line when nothing changes (same entries in another order
  included); "kernel.conf already says so".  _conf_next is the shared tail
  (`lfs-kernel` / `lfs-kernel --run ... to $ESP` / after the reboot).
  Rows print as `  name   description`; bluetooth-mtk's shortened.
- "tell about the config file we use ... where it is located": every run
  after the config loads prints `# settings  $CONF` and `# ESP  <dir>`; an
  ESP from kernel.local says so, with kernel.conf's beside it.
- ESP had stayed NimGnu-dev from kernel.local (1.14.472) after editing
  kernel.conf -- "super irritating"; then "think we need the local file
  for the lfs buildsystem, but im now booting it normally... so best would
  to inform to remove".  Kept for the chroot; outside one (/proc/1/root
  same as /, root only) a run says `rm /etc/pkgusr/kernel.local`.  README.

## 1.14.535 -- no launcher hides a system command; Bluetooth as modules

- "we cannot call the script "git" ... as that will get called instead of
  the original git command".  sway.stack: `app git name=mygit` (git-nimbin in 536; the account
  stays u_git: its browser profile and logins).  _launcher_hides(who, app):
  /usr/local/sbin.. /bin (PM_SYSTEM_BIN_DIRS for tests) has <who>, and the
  launcher does not run that very command (browser-mini's does: hiding the
  plain one is its job).  _write_launcher refuses it and removes an older
  one of ours by that name (_launcher_files, shared with remove-launcher).
  `user remove-launcher --hiding [--run]` sweeps every one of ours that
  hides a command; app-users.sh runs it after the launcher pass (a rename
  leaves the old ~/bin/git behind).  The plan warns before the run
  (_app_name_hides) and re-runs a cached entry that hides one.
- modinfo btusb: "(builtin)".  "bluetooth should be a module ... i dont
  auto load modules i think ... as we do for cam and mic".  modules-off
  (1.14.534) is gone again: script, services.stack step, backup.conf line,
  README.  lfs-kernel bluetooth-mtk: BT=m BT_HCIBTUSB=m (BT_HCIBTUSB_MTK=y,
  a bool of btusb) BT_RFCOMM=m BT_BNEP=m, no built-in firmware.
  _KDEV_FW_RETIRED: `enable`/`disable` of the row take the old
  mediatek/mt7925/BT_* out of FIRMWARE_BUILTIN.  To apply:
  `lfs-kernel enable bluetooth-mtk`, `lfs-kernel`, reboot.  If udev does
  autoload btusb after all, that is the next question (not assumed).
- Tests: block after 534's -- hides/entry/writer/sweep/stack name, the
  kernel row; the app-users stub knows `user remove-launcher`.

## 1.14.534 -- private launchers; an app entry needs its launcher; modules-off

- "a temporary user to run the big or mini browser in private mode ... big
  will need acces to cam and mic ... such a temp user ... i could easily
  create".  App lines take private=yes (10th app-users.conf field; `user
  launcher --private`): the launcher's su -c line gets a prelude -- a home
  in /dev/shm/private-<acct>.XXXXXX (HOME and the XDG dirs), a flock on
  <dir>/.lock held by the session and everything it starts, trap rm -rf on
  EXIT, and at each start every such dir whose lock nobody holds is swept.
  sway.stack: u_private with private-big (display,audio,camera),
  private-mini (display,audio) and `private` (run="{}": the program is what
  you type -- cmd_user_launcher accepts {} as the first word).  No
  bubblewrap: the account already cannot read other homes, and webkitgtk
  runs its own bwrap sandbox inside (nesting is the risk).  apps.stack
  documents private=.
- vision.stack showed `app tesseract/image_to_text done` with no
  ~/bin/image_to_text.  Cause on the machine unknown (asked for ls ~/bin and
  PATH).  The plan now re-runs a cached app entry whose launcher is missing
  (_app_launcher_missing: launcher or desktop wanted, ~main/bin/<name> absent).
- "the kernel module should not be loaded by default. we handle that with
  the bluetooth script": cfg modules-off (services.stack, after leds) --
  /etc/sysconfig/modules-off MODULES_OFF="btusb" written once,
  /etc/modprobe.d/modules-off.conf "blacklist btusb"; --check; says when a
  module is built in (a blacklist cannot stop it) or loaded now (left
  loaded: a headset may be connected).  backup.conf carries the list.
- tty1 double prompt: told the inittab sed (drop --noclear for tty1).
- Tests: accounts + private, LAUNCHERS 29.

## 1.14.533 -- no image_to_text as the desktop user; tesseract check ignores TESSDATA_PREFIX

"type image_to_text: /usr/bin/image_to_text ... im missing the local
script".  The launcher comes from vision.stack's LAST entry (the app line);
anything that stops the stack earlier leaves none.  Not known which step
stopped it on the machine -- asked for the run's end.  One candidate made
impossible: tesseract's expect= read TESSDATA_PREFIX (the old system's
/usr/src/tesseract/tessdata may be set in a profile) -> now
`env -u TESSDATA_PREFIX tesseract --list-langs | grep -qx eng`.
image_to_text, run by the desktop user (/etc/pkgusr/desktop-user) with no
launcher, now refuses and names `packagemanager stack vision --run`
instead of reading the screen as that user.

## 1.14.532 -- quieter stack runs; no first-install pause; image_to_text as the account

From `stack vision --run`: "it feels a bit spammed".
- _install_via_self prints `--ignore <80 from avoid.stack>` instead of the
  names, and runs the install with PM_IN_STACK=1; build_install_plan then
  skips its 4-line avoided note (the stack header said it).
- "N installed dependency(ies) are older than the book" listed cracklib
  2.10.4 vs 2.10.3: behind only when _version_order != 1.
- lfs-phases _pp_fetch: a nested _pp_wget (nested so tests that slice
  _pp_fetch keep working): "fetching <file> from <host>", wget -nv captured,
  "  <file>: <size>"; on failure wget's text with URLs over 80 chars cut.
- "First check the install file ... Press enter to continue" (lfs-helper
  pm-install, first install): packagemanager's main() sets
  PM_FROM_PACKAGEMANAGER=1 for its children; then one line instead.  Still
  asked when someone runs `lfs-helper pm-install` by hand.  PM_YES is NOT
  used for this: it answers real questions (groups, other trees).
image_to_text, run by n76310 straight from /usr/bin (the app line had not
run yet; the stack was still building): "no language data in
/usr/src/tesseract/tessdata" -- the old profile's TESSDATA_PREFIX.  Now it
hands over to ~/bin/image_to_text when that launcher exists (so it runs as
u_tesseract whatever PATH says), and takes TESSDATA_PREFIX only if it holds
*.traineddata, else /usr/share/tessdata (exported for tesseract).

## 1.14.531 -- tesseract + image_to_text as u_tesseract

"on my old system i had ... su - u_tesseract -c image_to_text | tee
/dev/stderr | wl-copy".  tesseract-5.5.3 IS a BLFS 13.1 page (leptonica
required); the page installs the engine only.
- vision.stack: `book tesseract` (expect: --list-langs has eng) and
  `app tesseract name=image_to_text share=display dir=no desktop=no icon=-
  run="/usr/bin/image_to_text {}"`.
- machine.conf [tesseract]: install_after downloads tessdata_fast's eng,
  deu, osd into /usr/share/tessdata (tesseract's own dir, its files; no
  TESSDATA_PREFIX).  Branch `main` and the three files checked with git.
- mytools/image_to_text (/usr/bin): no arg -> slurp + grim region; FILE; -
  for stdin; languages = every *.traineddata but osd (IMAGE_TO_TEXT_LANGS
  overrides), each checked; Esc -> exit 1, no output.
- Launcher template: when stdout is not a terminal the script(1) output
  goes through `tr -d '\r'` (the pty made CR LF; the clipboard got CRs),
  exit status from PIPESTATUS[0].
- Tests updated deliberately: accounts list + tesseract, LAUNCHERS 26,
  vision targets + tesseract.  README: one paragraph.

## 1.14.530 -- deps --reverse: who relies on a package

"do we have a command to list all packages that rely on rust?"  `links
rust` says linked by 0 (nothing loads its libraries) -- true and useless
for rust.  `deps <pkg> --reverse` (-R): every installed package whose page
names it (required/recommended/optional, from install_last, resolved with
late-deps' _resolve_dep), whose build script runs one of its programs
(the target's /usr/bin and /usr/sbin names, whole-word: cargo-c is not
cargo; the dependency lists are cut out of the script first), or whose
files load its libraries (the link graph).  One row per package, the
reasons joined.  Grouped help: "deps <pkg> --reverse".

## 1.14.529 -- web fonts via FreeType+brotli (no woff2); a step undone mid-run runs

webkitgtk 2.54, rebuilt with machine.conf's USE_WOFF2 = ON, links no woff2
(ldd/links show none); the svn book keeps -D USE_WOFF2=OFF: "upstream now
prefers FreeType (built with its optional dependency Brotli) for the WOFF
support", woff2 "(deprecated)".  1.14.203's approach is reversed:
media.stack no longer builds woff2 nor probes webkitgtk for it;
machine.conf drops USE_WOFF2 = ON; wayland.stack builds brotli before
harfbuzz (whose plan brings freetype2) and adds `book freetype2` with
expect "ldd libfreetype.so.6 | grep libbrotlidec".  The 1.14.203 test now
asserts the opposite.
`stack services --run`: shadow-pam rewrote /etc/pam.d/su without app-users'
pam_exec line and said "services.stack runs it next" -- the plan had judged
app-users done (its expect passed at plan time) and the run skipped it.
The run loop now re-checks a cached cfg/check's expect= where it would run.

## 1.14.528 -- late-deps reads a dependency's FIRST install; probe once each

After `late-deps --rebuild --run` (53 rebuilt), `late-deps` listed 18 more:
git "built 12-04, curl installed 1 day later" -- curl had just been
rebuilt.  The dependency's time was _built_when (pkg.lst = LAST install),
so every rebuild made its dependents look early: it never converges.
_first_installed(home): <home>/.first-installed, written on first sight,
seeded from the oldest of pkg.lst / install_last / log/* (logs keep the
10 newest, so the seed is good while a package has had few runs).  Used
for the dependency in the problem scan and in the per-package view; the
package's own time stays its last install.
`probe` walked every stack WITH its includes: webkitgtk 3x, leds/syswatch
2x (once sent to `stack system --only leds`), "7 of 139 failed" = 3.  Now
each (target, check) once, under the stack whose own lines declare it
(_stack_own_targets).
Told: leds/syswatch were never run (`stack services --run`); webkitgtk's
woff2 probe: asked for ldd / `links webkitgtk` output.

## 1.14.527 -- links: resolved like the loader; the whole system as one tree

First look on the machine: `links rust` said "links to libreoffice",
`links curl --tree` had python under libreoffice and libreoffice under
python, and `links glibc` was all zeros ("5 from no package: libc.so.6").
Two causes: (1) a NEEDED soname was matched to whichever package announced
it -- libreoffice keeps private copies of system libraries in its own
program/ dir; (2) the LFS book's packages have no pkg.lst (their build
keeps manifests) and early ones are root's files.  Now each ELF's
RPATH/RUNPATH ($ORIGIN expanded) is cached with its NEEDED (_elf_dyn_full;
_elf_dynamic keeps its 2-tuple), and _link_graph resolves like the loader:
the file's own dirs, then `ldconfig -p`, then the system lib dirs; the file
found belongs to its owner (_path_owner_pkg: uid, or for root's files the
LFS manifest index).  Unresolved -> "!" (shown as MISSING).  The graph is a
dict now: {'edges': pkg -> {provider: {sonames}}, 'provides': ...}.
_pkg_files: pkg.lst, else $LFS_PKGUSR_DIR/manifests/<pkg>.files.
"also id like to have a command to get a whole system tree for all
packages": `links` with no name / --all -- from what nothing loads down
(--up: from the bottom), each package spelled out once then "(above)",
cycles reached afterwards, a line of packages with no links, and the
MISSING list.

## 1.14.526 -- the link graph; an update rebuilds what loads a renamed library

"if updating woff id hope that all my programs use the new wof,- so we
should upgrdade thoose packages too ... something like a tree structure
where we keep track of all deps (must be bidirectional) ... we shall not
brak with an update".
- The link graph: per package, from its pkg.lst, each ELF file's SONAME
  (provides) and DT_NEEDED (needs, minus its own) -- _pkg_links, cached in
  LINKS_DIR (/var/lib/pkgusr/links/<acct>.json, PKGUSR_LINKS_DIR) keyed by
  pkg.lst mtime+size.  _link_graph / _linked_by / _links_to.
- `packagemanager links <pkg>` (alias deps-of): provides (old kept ones
  marked), links to, linked by; --tree walks "what loads it" (--down: what
  it loads), --depth, repeats marked "(above)".
- update --run: _orphan_sweep records what it KEPT for other packages
  (_KEPT_LIBS); after the plan, _follow_library_changes asks _needed_by who
  still loads each kept library, rebuilds them (`update <them> --reinstall
  --run`, nested with _no_follow), then _drop_kept_libs sweeps the old
  libraries again (still loaded -> kept, else removed, manifest rewritten).
  A failed follow-up leaves the old library: nothing breaks.  --no-follow
  says it and skips.
- The dry run's UPDATE rows say "linked by N: ... -- rebuilt in this run if
  a library name changes" (graph read once per dry run).
- rebuild-needed --run: after rebuilding the users of an old library
  (_RB_LEFTOVERS now package -> paths) it drops those old libraries too.
- README: the update guarantee + `links`.

## 1.14.525 -- --clean keeps what a kept library loads; rebuild-needed blames its users

After `update woff2` (1.0.2 -> 1.0.3; woff2's soname is the full version):
"browser-big: error while loading shared libraries: libwoff2common.so.1.0.2".
_orphan_sweep kept libwoff2dec.so.1.0.2 (webkitgtk links it) but removed
libwoff2common.so.1.0.2, needed only by that kept file of the same package
("files of this package go with it" -- not a kept one).  Reproduced with
the 1.14.524 code on a gcc fixture.  Now a closure: every kept library's
DT_NEEDED that a vanishing file of this package serves is kept too.
Then `update browser --run --yes` ran rebuild-needed: "woff2 links
libwoff2common.so.1.0.2, which nothing here provides" -> rebuilt woff2
(1.0.3; never touches the 1.0.2 file) -> same report.  _old_version_lib
(the package's dev link points at another file) -> the packages that load
the old library are named instead ("webkitgtk links libwoff2dec.so.1.0.2 --
woff2's old library, kept for it ..."), plus "then: clean-old woff2 --run";
an old library nothing uses -> "(woff2's old files)" row, clean-old hint.
User told: restore libwoff2common.so.1.0.2 from the old build tree or
/mnt/OLD if there is a copy, else rebuild webkitgtk; then clean-old woff2.

## 1.14.524 -- --run is the yes

`update --run` asked "Update 1 package(s) now?" -- "we dont need that
request as i already pass the --run arg".  Removed the second confirmation
from update, install, clean-old and a local build (install_local).  Kept:
"Found a dry-run ... Use it?" (re-scan or not is a real choice) and
"Package-user X doesn't exist -- create it?".

## 1.14.523 -- update: one report in sections; svn-built deps stay svn

"make it a better layout ... easier to view/read/understand".  `update` now
prints: header + "N package(s) · BLFS <book> · k read from svn", one count
line (to update · current · left alone · not judged here -- adds up to N),
then sections UPDATE (versions without the name, book label), LEFT ALONE
(from git + newer here than the book, one row each, the command under its
group), NOT JUDGED HERE (no version recorded / no install record / not in
BLFS + the LFS answer), RUN (the exact command; dim notes).  resolve_script's
"-- regenerating" and run_blfs's "read from <book>" are quiet while the
plan table is built (_PLAN_QUIET, _QUIET_BOOK_NOTES).  The requirement
report names only requirements OLDER than the page asks (gnupg2's newer
libgcrypt was listed) and returns whether it printed; "this plan updates
N" is said only after it.
"did we picked the svn version cause they where deps? than we should stay
at svn": yes -- consider() builds a dependency from the requester's book
when that book has it newer (mpv/webkitgtk read svn), but that lived one
run.  _built_from_stack_book (in _book_override): installed newer than the
default book, and a stack's from-book has it at that version or newer ->
that book.  When the default book catches up, the package goes back to it.

## 1.14.522 -- update: newer here than the book is not an update

`packagemanager update` planned 11 packages backwards (CrackLib-2.10.4 ->
2.10.3, GnuPG-2.5.24 -> 2.5.21, Ruby-4.0.10 -> 4.0.6 ...): built from a
newer book than the 13.1 it reads now, and `not _same_version` was taken
for "behind".  _version_order (numbers after the last '-' + digit; None
when the names differ or only letters differ) -> installed newer goes to
`ahead`, listed "NEWER here than the book -- left alone", counted in "Of N
checked".  --reinstall does NOT take them back (late-deps and
rebuild-needed pass --reinstall; a rebuild that downgrades is not one): a
named --reinstall warns and points at `update <pkg> --local
<home>/install_<installed>` when that script is there.  New --downgrade
(named packages only) builds the book's older version.  install_tag says
"(newer than the book)" instead of "(book is newer)".
Also asked (not changed): tty1 shows the login prompt twice after boot,
the other ttys once.  Most likely an agetty reload (/run/agetty.reload
touched, or a netlink address event when /etc/issue has \4/\6): tty1 is
--noclear, so the reprint lands below instead of on a cleared screen.
Diagnosis steps given; waiting for the answer.

## 1.14.521 -- migrate-scripts: stack git scripts are not the book's

After 1.14.520: 6 hand-merges left -- gst-plugins-rs, opencv, sdl3, seatd,
wlroots ("no checksum") and libdisplay-info.  The five are stack `git`
entries: their scripts (origin=packagemanager, the template) are written
from the stack line; sdl3's left side was the book's SDL3-3.4.14 tarball
against release-3.4.22 from git.  The user adopted the left for
gst-plugins-rs (its git script was replaced by the book's; told how to put
the .bak back).  classify_script: `own` (origin=packagemanager, or
is_git="1" in an older template) -> not compared, counted on its own line.
And the 19 "book changed": scripts carrying machine.conf's options / the
SysV page's switches were compared with the bare book, auto-migrated to it,
merged again at the next build, offered again.  _as_this_machine builds
the book script + _apply_machine_opts_inner + _apply_sysv_switches
(resolve's order) quietly; equal -> up-to-date.

## 1.14.520 -- migrate-scripts: no hand-merge for scripts nobody edited

"207 to hand-merge (you edited them)" -- "i have not editted a single
file".  acpid's vimdiff differed in the stamp alone; its right side read
    ### generated by blfs 1.14.514 -- script format v23
    ### pm_md5=4826abd0cee8f206faae033edf618d69 origin=blfs
_restamp_md5 / _restamp_script (after a machine.conf merge, a SysV switch,
a hand-merge) inserted the checksum after "format vN", so " origin=blfs"
moved onto the checksum line, and script_edited's `\s*$`-anchored match
saw no checksum: "no baseline" -> hand-merge.  Reproduced exactly: the
sandbox's acpid with that restamp gives the same 4826abd0.  Now: the
checksum goes after the whole stamp line (a restamp repairs a split one);
script_edited reads the split form (removing the line joins it, so the
checksum is valid); _script_origin too; _script_norm ignores which blfs
release stamped it (acpid 1.14.514 == 1.14.519 below the stamp ->
up-to-date).  The report lists the hand-merge names under their count --
they were printed after the "from the LFS book" line and read as LFS's.

## 1.14.519 -- poppler-data: a skipped block's `cd` takes its followers

late-deps --rebuild stopped on poppler's install phase,
`make: *** No rule to make target 'install'` -- the OPEN BUG below, back
because the script was regenerated over the hand fix.  blfs: a block
skipped for its "If ..." that ends in a source-tree directory (relative
`cd`/`pushd`; not `..`, not an absolute path) skips every block after it up
to the next heading -- they were written for a directory nobody entered.
Those keep their stream (a root block stays in install) and come back with
their variant when `_enable_one_alternative` enables it (webkitgtk,
okular).  Whole-book diff, both books: poppler (fixed), webkitgtk (its
second `ninja install` now commented -- `_drop_orphaned_variant_install`
matched only the pre-1.14.212 marker), okular (a comment line).
lfs-helper: a dependency line BEFORE configure's last "done" line (cmake's
build files written, meson's build targets, config.status's Makefile) was
optional -- not a cause (`_configure_went_on`); and the repair never
installs the package that just failed as its own provider (poppler rebuilt
poppler four times, nested).

## 1.14.518 -- syswatch: battery alerts, the critical poweroff, the bar's data

"maybe its better we create something like a management service/program,
so my bar dose not have to do that": swbr read the battery, decided the
warnings, ran `poweroff` at 1 % as the user (needs root) and sampled /proc
for its workspace dots.  stacks/mytools/syswatch (python3, /usr/sbin, root,
SysV service S45/K20) does it from boot, bar or no bar:
/run/syswatch/battery (capacity status ac watts minutes updated, key=value),
/run/syswatch/cpu (`# cores= interval= updated=`, then `pid ppid cores comm`,
busiest first), /run/syswatch/state.  Alerts once per level on the way down
(re-armed above the level or on the cable); at CRITICAL only the critical
line, then CRITICAL_ACTION after CRITICAL_GRACE unless charging -- then
`info: ... called off`.  Lines go to the desktop user's swbr.fifo with
O_NONBLOCK: no reader, line dropped (and logged) -- never a hang.
poweroff stays the default: hibernate needs resume= (and on btrfs the
swapfile's offset); without resume= it falls back to poweroff.  LEDs stay
a udev rule (they must be off at boot, before any daemon).
stacks/syswatch.sh (cfg syswatch, after leds): /etc/sysconfig/syswatch
once, the boot script, links only when the script is new, (re)start unless
in a chroot.  backup.conf [system:boot] carries /etc/sysconfig/syswatch.

## 1.14.517 -- cfg leds: LEDs that stay off

"turn of my thinkpad dot light on startup (save battery)": echo 0 into
tpacpi::lid_logo_dot lasted until the next boot.  stacks/leds.sh (after
cfg lid in services.stack): /etc/sysconfig/leds (LEDS_OFF, written once,
default tpacpi::lid_logo_dot), /etc/udev/rules.d/60-leds-off.rules (one
add-rule per name, kept for LEDs not here yet), /usr/sbin/leds-off (now,
and from /etc/acpi/lid.sh after "resumed": the firmware relights the dot
on wake).  --check: list, rules, program -- not the live LEDs.
backup.conf [system:boot] carries /etc/sysconfig/leds.

## 1.14.516 -- umpv runs as u_mpv

"the first user touching the socket file will be the only one able to use
it": umpv reaches its player through $XDG_RUNTIME_DIR/.umpv, created by
whoever started mpv, mode 600 (srw------- u_mpv) -- and umpv's connect
raises PermissionError, uncaught, for anyone else.  media.stack: `app mpv
name=umpv share=display,audio dir=no run="/usr/bin/umpv {}" desktop=no`
-- a launcher ~/bin/umpv like the playlists, so every call runs umpv as
u_mpv and files are handed over; the absolute path keeps the account's
shell off a launcher of the same name.  The shared-users block counts 25
launchers now.

## 1.14.515 -- migrate-scripts leaves the LFS book's scripts alone

migrate-scripts on the new system opened gcc for a hand-merge: LEFT the
BLFS page "GCC-16.2.0" (a rebuild with fortran, go, objc, obj-c++, m2,
no LD=ld / --disable-bootstrap, no cpp link, no sanity checks), RIGHT the
LFS chapter-8 script (origin=lfs).  classify_script compared every
canonical script with the BLFS page of the same name; _is_lfs_book_script
existed and was used only by the format check.  Now an origin=lfs script
is "lfs-book": not generated, not compared; migrate-scripts counts it
("from the LFS book -- lfs regenerates them"), script-status shows it.

## 1.14.514 -- stack update judges what the entries pulled in

"how it comes that we just talk about 62 packages while my system has
387".  `stack update` judged the stack's own lines (66 book, 62 git/tar);
the book dependencies a build of them installed were judged nowhere but
in `stack --status`, which counted them "behind" and pointed at `stack
update`.  _stack_dep_packages(entries, avoid): the status walk (each book
entry's deps=, the avoid list) as one function, used by both.
_stack_update adds `dep` rows -- _book_view per dependency, each against
its own book -- so --run updates them too, counts them in the summary,
and accounts for every package user: "this system: N packages -- E
entries, D dependencies, O other (the LFS core above, config steps, what
no stack names)" with `packagemanager update` for all of them.  Entry
names come from the rows (the 1.14.491 harness passes None entries).

## 1.14.513 -- the desktop user's device groups

"my default user is not able to set the backlight".  init-accounts makes
the login account with `-G users` only, and nothing added more; light's
udev rule gives /sys/class/{backlight,leds}/*/brightness to `video`
(sway.stack's own comment said the user "must be in video" and only cfg
power added a group).  sway-session.sh step 4: DESKTOP_GROUPS (default
"video audio" -- backlight, cameras, /dev/snd; the seat is seatd's, no
logind uaccess ACLs) via usermod -aG, each read back; a group the system
lacks is skipped and said; added, never removed.  sway.stack's expect
also wants the desktop user in video, so a done-cached step re-runs (and
the script's md5 changed anyway).  mytools.sh's hint: `useradd -m -G
users`, the groups come from sway-session.

## 1.14.512 -- all of ~/.ssh, and gitsync's config

gitsync on the new system: "no config at ~/.config/gitsync/gitsync.conf",
then "Identity file ~/.ssh/gitsync_ed25519 not accessible" and "Host key
verification failed".  [user:ssh] named config, authorized_keys and id_*;
the old .ssh also held gitsync_ed25519(.pub), known_hosts(.orig/.old), an
`agent` file.  backup.conf: [user:ssh] is ~/.ssh whole, without agent
and known_hosts.old (editor ~ files were excluded already); [user:git]
adds ~/.config/gitsync.  lfs-backup 1.3.13: SECRET_RE covers every file
in ~/.ssh (a key's name is its owner's choice), so a loose key comes back
600.

## 1.14.511 -- make install replaces package-fixes.conf

The first `update mpv --reinstall` on the new system built mpv without
umpv: no `[mpv] install_after` line in its output.  A package-fixes.conf
that came from `lfs run` has no .shipped record, so `make install` took a
differing one for the user's, kept it and wrote package-fixes.conf.new.
Its own header says it is the tools' file (yours go in machine.conf): it
is now replaced like a check script, the old one kept as .bak.  (The user
then said "my fail, all good" -- umpv is there; the cause on the machine
is not confirmed, the Makefile gap is real either way.)

## 1.14.510 -- the dev projects move with lfs-backup; umpv with mpv

"the backup mechanism dose not somehow keep track of my dev packages".
lfs-backup 1.3.12: `whole <path>` lines -- each directory matched is one
unit (unit column "=<dir>"), restored whole or left alone when this system
has used it (a .new inside a git repository is a branch); not in plans.
[user] lines may be absolute: the main user's file outside the home, back
as the new main user's, and so are the directories made for it (a hub
owned by root breaks `git push local`).  backup.conf: [system:dev]
/etc/pkgusr/dev-sources.conf, [user:dev] whole /srv/git/*.git.
packagemanager: `dev --setup [--run]` -- every project in
dev-sources.conf: a missing checkout is cloned from its hub (as the hub's
owner, remote `local`), then --hub for it (permissions, trust, remote); a
hub not named <hubdir>/<checkout name>.git is refused with the command.
`dev` (list) says NO CHECKOUT AT and ends with the --setup line when a
project is not set up.

"also we miss to install umpv alongside mpv": TOOLS/umpv is not installed
by mpv or the book.  New key `install_after` (machine.conf /
package-fixes.conf): lines run at the end of install_pkg, in a subshell
from the source top (_pp_enter_source), each `|| exit 1`; marked, so a
changed value replaces the block.  package-fixes.conf [mpv] install_after
= install -vm755 TOOLS/umpv /usr/bin/umpv.  "install_after" joins `ours`
in _warn_unknown_meson_opts (else dropped as an unknown meson option).

## 1.14.509 -- wifi disconnect says what it did

"wlp194s0: left the network" -- "dont realy understand that message".
disconnect and down now say which network was left, what was stopped
(runs_on_card, shared with connect's "free card" line), and whether the
card is still on; "was not connected" when nothing ran.  The test's fake
wpa_supplicant pid is above pid_max: stop_card's `kill` is bash's own and
cannot be stubbed.

## 1.14.508 -- net-wifi repairs the boot whatever WRITE says; checks re-run

Boot of the new system: "CTRL: Invalid group 'wpa_supplicant'", then
wpa_supplicant-wlp194s0.conf and wpa_supplicant-bak-20261202-140732.conf
"not present".  net-wifi knew all three, but with WRITE=no only as todos,
and `check net-wifi` was cached as done by the 1.14.503 run -- a check's
script change never re-ran it (only cfg had the md5 since 1.14.462).
net-wifi now makes three repairs regardless of WRITE: the group a wpa
config names for its control socket, ifconfig.*.bak-* moved to
.net-wifi-backup, and its own (MARKER) profile beside one of the user's
retired.  With several user profiles for one card, the one whose wpa
config exists is checked, and each other ONBOOT=yes wpa profile without a
config is a todo with its mv line.  packagemanager: check entries keep
the md5 of their files like cfg, and run again when it changes.  The
1.14.502 block's "WRITE=no: said, not done" now expects the repairs.

## 1.14.507 -- merge never takes an fstab whole; big directories one line

setup-system's merge: `a` at /etc/fstab took the old system's file, and
with it `/swapfile none swap defaults,pri=1` over this system's
`/swap/swapfile swap swap noauto` (lfs writes noauto: the swapfile
bootscript S41 switches it on after mountfs).  fstab is now like the
account databases -- no n/a -- with its own `m`: fstab_merge keeps every
live line whose mount point is / or whose type is swap, puts the backup's
line in place of a live one with the same mount point, appends the
backup's other mounts in order (a bind after what it binds); the result is
shown as a diff and written on `y`.  Output: a directory entry of more
than DIR_LINES (10, LFS_BACKUP_DIR_LINES) files is one line in list,
create, show and restore's created list (~/.vim was 950 lines); the unit
is recorded as the manifest's 8th column for directory entries too.
wifi list: only files with a network={ block (hsnr.pem was listed); a
file of several networks says so.  The 1.3.0 merge-n test used fstab as
its sample file -- now /etc/hosts.

## 1.14.506 -- lfs-backup: application accounts left in install

`lfs-backup list --only logins,mail` on the old host: every line "(not
there)", while /home/shared_user/u_claude/.local/share/wkview existed.
is_pkg_account counts members of `install` as package accounts, and the
old host still has every application account in install (pre-1.14.500
layout).  app_accounts now excludes only a `package <name>` comment (the
prefix already tells u_ from p_).  A line no account has reads
"u_* ~/... (no application account has it)", and no application account
at all is said once, with the prefix looked for.

## 1.14.505 -- wifi shows every step; lfs-backup carries the logins

wifi: "i need more verbose output ... do we turn the card on? do we
ping"; the router was restarting, so joined + address + "does not answer",
exit 1.  Now one line per step (network, driver, free card, card on with
rfkill, supplicant with its own start messages, joining with each
wpa_state, access point/band/signal, address, router, name, internet).
A failed name lookup pings the name servers outside to tell DNS from no
internet.  On failure a terminal is asked: retry / wait until online
(WIFI_WAIT_ONLINE) / join again / keep the router only (exit 2) /
disconnect; without one, a joined card is kept.

lfs-backup 1.3.9: [app:NAME] sections -- `~` is every application
account's home (user_prefix from packagemanager.conf; not package
accounts).  Stored as `~claude/...` under files/app/, an 8th manifest
column names the unit (the directory the line matched).  Restore decides
per unit first: no account here -> waits; a file there that differs ->
"IN USE HERE, left alone"; else created as the account's (ids from the
tree's passwd, new directories 700).  Never a .new: half a profile, or
cookies.sqlite.new, is no login.  Plan, merge and clean skip app data;
list/create/show print one line per unit.  --account old=new for a
renamed account.  create warns when an account is running.  backup.conf:
[app:logins] (~/.local/share/wkview, ~/.config/browser-{mini,big} -- the
Browser README's data paths; ~/.cache/wkview stays) and [app:mail]
(~/.claws-mail, ~/Mail; imapcache/newscache excluded).

## 1.14.504 -- wifi ships with mytools, rewritten

The user's /usr/bin/wifi (fetched raw from scripts/Administration/wifi)
relied on the dhcpcd that `ifup wlan0` starts; when ifup failed on the
group, wifiStudium associated and never asked for an address.  Now
stacks/mytools/wifi, a `file` SOURCES line: `connect` stops the card's
ifup/dhcpcd/wpa_supplicant, runs ONE wpa_supplicant on a 0600 run file
in /run/wpa_supplicant (ctrl_interface with the group only if it
exists, country= added), its own `dhcpcd -b`, and checks each step
(association with a hint per wpa_state, address, gateway, WIFI_PING).
`new` stores wpa_passphrase's key without the plain `#psk`; `list`
flags pinned bssids and world-readable files; `remove`, `scan`,
`active`, `up`, `disconnect`, `down`.  Settings: /etc/sysconfig/wifi.
Block 504 stubs every command and replays connect/new/list.

## 1.14.503 -- net-wifi reads the wpa service's real config path

The second boot: still "CTRL: Invalid group 'wpa_supplicant'", plus
"wpa_supplicant-bak-20261202-140732.conf not present" -- the net-wifi that
ran in the chroot was pre-1.14.502 (it wrote ifconfig.<if>.bak-<date> next
to the profiles; 502 writes none there).  Checking why showed a second
bug: the blfs-bootscripts wpa service says
CFGFILE=/etc/sysconfig/wpa_supplicant-${IFCONFIG##*.}.conf, and net-wifi's
path pattern had no '#' or '*' -- it matched nothing since 1.14.488, so
WPA_DIR stayed the /etc/sysconfig/wpa_supplicant/ subdirectory.  Pattern
fixed; NET_WIFI_SVCDIR for tests; the block replays the user's layout.

## 1.14.502 -- net-wifi: profiles, the control socket's group, backups

First boot of the new system: wpa_supplicant "CTRL: Invalid group
'wpa_supplicant'" (the carried wpa_supplicant-wlan0.conf has
ctrl_interface=... GROUP=wpa_supplicant), then "wpa_supplicant-wlp194s0.conf
not present".  The user's ifconfig.wlan0 is a PROFILE (IFACE=wlp194s0; the
wpa service reads wpa_supplicant-${IFCONFIG##*.}.conf), and net-wifi had
written ifconfig.wlp194s0 for the same card.  net-wifi now: a card is
covered by any of YOUR ifconfig.* with IFACE=<card> (_user_profiles_for);
ours for a covered card is retired to $SYSCONF/.net-wifi-backup; checks use
the profile's file and config (_wpa_conf_for: by profile unless the
service reads ${IFACE}); COPY_WPA skips covered cards; the missing-card
check reads IFACE=; groups named by ctrl_interface GROUP= /
ctrl_interface_group= are made with WRITE=yes (groupadd -r).  Backups no
longer go next to the profiles (the boot script brought up
ifconfig.*.bak-* too); old ones are moved.  EAP configs (eduroam) count as
configs.  "off at boot too: sed ..." for a profile with ONBOOT=yes.

## 1.14.501 -- every application account is an `app` line

"make sure we have one clear point to set up the shared users ... the same
for all of my shared users."  All 22 app-users.conf lines are `app` lines
now (field-for-field identical, checked): sway.stack after gitsync (browser
x4, the sites, dokus x3), media.stack after `book mpv` (orchester, lieder),
apps.stack libreoffice (new: display, dir, no {} -- a read-only copy cannot
be saved) and claws-mail.  apps.stack's header is the options reference
(name run share dir desktop launcher groups icon setup).  app-users.conf
ships empty but is still read.  Several launchers per account: done key
`app <account>/<name>` (_entry_key, _app_label); the runner runs
app-users.sh once per account per stack run (_app_ran).  setup= becomes an
@setup line in `user app-lines` (--names for the check).  cfg app-users:
expect is `app-users.sh --check` (accounts from the stacks + conf); with no
accounts yet the step does the shared parts and exits 0.

## 1.14.500 -- `app` stack entries; application accounts leave install

"claws-mail should have been a shared user ... within the stack file".
New entry kind `app <account> run= share= dir= desktop= launcher= groups=
icon= name=` (the app-users.conf columns; _app_entry_check rejects unknown
keys, '|', bad names).  The runner runs stacks/app-users.sh with
APP_USERS_ONLY=<account> at the entry's place; app-users.sh reads its conf
plus `packagemanager user app-lines` (all stacks' app entries; --account,
--existing) and filters to ONLY, so an account is the union of its lines
everywhere.  A full cfg app-users run reads stack lines of existing
accounts only.  Done record keeps md5 of the line (_app_sum); re-run when
the account is gone or the line changed.  apps.stack: app claws-mail
(display, dir).  The 16 web-app/personal accounts stay in app-users.conf.

`user list` (old host) showed every account in `install`: add_package_user
adds it.  _setup_application_user step 0: _leave_install_group.  cfg
app-users expect fails while a managed account is in install.

## 1.14.499 -- claws-mail 4.4.0 vs libical 4

The first claws-mail build stopped in src/plugins/vcalendar (invalid
initializer, icaltime_subtract undeclared): 4.4.0 (March 2026) predates
libical 4 (BLFS 13.1); upstream fixed it in git (bug 4942, June-July 2026:
HAVE_LIBICAL_V4), no release yet.  The build line passes
--disable-vcalendar-plugin only when libical >= 4 is installed AND
vcal_folder.c has no HAVE_LIBICAL_V4 -- the next release builds it again.
git.claws-mail.org and claws-mail.org are not reachable from the sandbox,
so no backported patch (the fix is several commits with configure.ac).

## 1.14.498 -- info bash is quick; webkitgtk's chosen build; claws-mail

`info bash` waited for `lfs update --porcelain --include-current`, whose
loop called _find_lfs_package per installed manifest (BLFS ones too, each
walking the book twice before failing).  cmd_update now indexes the one
section walk it already did (_lookup); info passes the package name.

webkitgtk "missing: program WebKitWebDriver" was true: the script runs the
page's GTK-3 build (it alone passes ENABLE_WEBDRIVER=OFF) and machine.conf's
USE_GTK4=ON made it a GTK-4 build.  _take_chosen_variant: a machine.conf -D
value that matches a skipped variant block (one carrying most of the active
build's options) makes the active build that variant -- options only the
active build has go, the variant's values come in.  Takes effect when the
script is regenerated (next update, or --reinstall --regenerate).

apps.stack: libetpan (git, latest:1.* -- 2.0 is a new major; it is claws'
IMAP/NNTP) and claws-mail (tar, claws-mail.org/releases/{version},
needs=gtk3,gnutls, --disable-manual --disable-fancy-plugin).  Not in any
BLFS book any more.

## 1.14.497 -- info: readable, newest version and its source

"make the output better layouted ... if its newest or can get upgrade (to
which version) and where it is coming from ... the need attention part is
trash ... the coloring is not working".  print_package_info: header
`name  <state>` in the list's words (current / update available / not
installed / broken), rows installed, newest (+ where from: BLFS book
<label>, BLFS svn, LFS book via `lfs update --porcelain --include-current`,
git ref spec, release tarball), update command, stack (defining stacks;
"not built yet" when the stack is in use), account, check (verify verdict,
only when not fine), about (first paragraph only -- the stored text has the
book's dependency notes leaked in), download, deps wrapped (lists from
blfs debug parsed, not Python reprs; blfs debug prints `info` now).  No
"need attention" for not-installed packages.  Colours: two dicts were both
_STATE_COLOR; the verdict one is _VERIFY_COLOR (info -s, verify).  assess
fills $VAR in targets from the script (LibreOffice's $LO_PREFIX).

## 1.14.496 -- clean-old cleans (it updated); no pinned tarballs

`clean-old --stack system --run` was `update <117> --reinstall
--install-only`: gst-plugins-rs rebuilt from a moved branch, then 67 book
packages offered with regenerated scripts (the user was told to answer n).
Now cmd_clean_old runs each package's install step from _install_script_of
(the build .pkgusr-installed names first -- also used by _reapply_install)
and the careful clean; no update code, a failure does not stop the rest.
An undone clean and an update with --no-clean leave
~p_<pkg>/.pkgusr-clean-pending; `clean-old` alone does those.

Pins gone: tar url={version} in a plain download directory (_dir_latest:
dmidecode, libnftnl, blfs-bootscripts); dejavu from GitHub (version_2_37 ->
2.37 in _tar_fill); fonts.sh takes the newest Nerd Fonts and Font Awesome
6.* (7 renamed the family) and records <dir>/.release.  Globs may hold
{pc:mod[:N]} (_pc_glob): vulkan-tools latest:vulkan-sdk-{pc:vulkan}.*,
libva-utils latest:2.{pc:libva:2}.*.  gst-plugins-rs latest:0.15.* (the
1.28 series; main was 0.16-alpha).  _git_pkg_state: a branch build whose
entry follows releases is judged by the newest allowed tag (HEAD already
there = current).  light stays on main: the fork has no tags.

## 1.14.495 -- git updates get their clean; no false opencv failure

From an update run: "--clean: no install script in p_xxhash -- cannot
reapply" for every git package (xxhash, fcft): _reapply_install looked
for install_<version> and install_<account>, a git/tar package's script
is install_<package>.  Their clean was undone, nothing lost; clean-old
does it now.  "updateed" / "Updateing": _verb_ing/_verb_ed.  opencv
5.1.0 failed on "ModuleNotFoundError: numpy" mid-log (an optional stub
generator) though the build finished: lfs-helper now counts Python
import errors only in the last 40 log lines.

## 1.14.494 -- late-deps in the shared table

"is there a nice command for the late deps? like also circular
dependencies" -- late-deps existed (1.14.159+: orderable / circular /
cosmetic, --why, --rebuild in dependency order with cycles as units).
Its report was per-package warning blocks; now _print_table: PACKAGE
BUILT CAN USE KIND "INSTALLED LATER BY" per section, the "in the stack:
put X before Y" lines under the orderable table, a footnote for gaps
under 6 h (one session: only a probe can settle it).  README section.

## 1.14.493 -- rebuild-needed; the stack parser is thread-safe

- After 492 the update table was right except seatd/wlroots/libsrtp said
  "git tag" (not following) -- wlroots offered 0.20.2 across its 0.19
  series.  Cause: _parse_stack_file kept _spliced/_including ON THE
  FUNCTION; _stack_rows runs _entry_view in 8 threads, each building
  _stack_source_map -> concurrent parses saw each other's "already
  spliced" and dropped includes (reproduced: 200 parallel parses of
  system.stack gave 11 different entry counts and "circular include").
  Now threading.local (_PARSE_TLS), and _stack_rows builds
  _stack_source_map/_stack_book_map before the pool.
- "if i update python ... packages compiled with an older .so": already
  there: update -R (book reverse deps), --clean keeps a library something
  still NEEDs, used-by, late-deps.  Missing was the after-the-fact check.
  `rebuild-needed`: _elf_dynamic (ELF64 LE, PT_DYNAMIC via mmap, no
  readelf) over _ELF_SCAN_DIRS minus modules/firmware/debug; a NEEDED
  soname no file basename / DT_SONAME / ldconfig -p provides (path-style
  NEEDED resolved with $ORIGIN); site-packages of a python3.N that is not
  the running python; /usr/lib/perl5/5.N not the installed perl.  Owner
  uid -> package.  --run: update <them> --reinstall --run, then scans
  again.  `update` is now cmd_update_checked: after --run it reports;
  with --yes it rebuilds.  A real scan of this workspace: ~20 s.
- "make sure we either remove the old data or we tell about a command":
  update's --clean (park, install again, judge; configs, other packages'
  files and still-NEEDed libraries kept; unpark all if the install fails
  -- 1.14.311 and on) is now the DEFAULT; --no-clean opts out (and the
  resume command keeps it).  `clean-old <pkg>... | --stack <name>` =
  `update <pkgs> --reinstall --install-only` with the clean, for
  packages updated before this (manifests are cumulative, so the old
  files are still listed).  Needs the build tree; without it the install
  fails and everything is unparked.

## 1.14.492 -- odd tags, verb order, the build book in the tree

First `stack update system` with 491: the shape was right, three things
were not.
- AVAILABLE showed libsrtp v2.6.0 -> cvsImport27Mar2013, bash-completion
  2.18.0 -> 20060301-alt06, xxhash v0.8.3 -> r42: _release_key compares
  raw digit groups.  _dotted(): where dotted versions exist, only they
  count (_latest_tag), and a dotted ref only has dotted newer_tags.
  (libsrtp/libnice still showed "git tag": their media.stack is the old,
  edited one -- media.stack.new waits; `stack media --take-new`.)
- `stack system update` was refused: cmd_stack swaps name/verb.
- "LFS core: 30 newer in the book it was built from" with udev ->
  Systemd-262.2 and iana-etc 20261106: that is the DEVELOPMENT book (a
  sysvbook graft pins the donor's udev 257.x; 13.1 was released
  2026-09-01).  The tree's config names build_book 13.1-sysv, but the
  file was not in the tree's store, so lfs update fell back to the
  default in silence.  _copy_build_book (chroot refresh, add only) puts
  the build book + wget-list + md5sums into the tree's
  /usr/share/lfs/books; lfs update says which book it compared with
  (porcelain: stderr "compared-with: ..."; human: a note when it is not
  the build book); _lfs_core_line names that book.

## 1.14.491 -- one update report; LFS core against its build book

`stack update system` on the user's chroot: releases ("would build"),
"Nothing to update from the BLFS book", a git list, ~70 "X is already
current -- not in the plan" lines, then lfs's report "Out of date --
comparing ... with the development book" (30 LFS packages) and "In the
BLFS book -- update those with blfs: <250 names>".  "isnt the stable book
stable ... why did we got old versions?"
- `stack update <name>` / `update --stack <name>` (no names): _stack_update
  -- _stack_rows (shared with stack show, remote), a table of the "update
  available" rows only, then one summary: N updates by kind, current (book
  label, git/releases), fixed-version tarballs, not built yet, in no book,
  and one LFS-core line (_lfs_core_line: `lfs update --porcelain`).  --run
  hands exactly those names to `update` (dependents as before).
- lfs update: compares with build_book, else the book most installed
  packages' VERSION '# from:' names (_built_from_book), else default.  It
  was the default = development book on their system: the 30 "old"
  packages were current with what they were built from.
- _lfs_update_report: only the LFS part (drops "In the BLFS book" /
  "In neither book").
- Tarballs built before they followed: _installed_release reads the
  version from the installed script's link (openvpn/jq said "would build"
  the version they had); GitHub archive/refs/tags URLs read too.
- Real updates in their output: openh264 2.7.0, yt-dlp 2026.11.23,
  exfatprogs 1.4.5, seatd 0.9.3, wlroots 0.19.3, sdl3 3.4.22, opencv
  5.1.0, gst-plugins-rs (main moved) -- none from a book.

## 1.14.490 -- nothing pinned: follow the newest stable release

"if possible dont pin git repos so i can easily update them! (or search
for most recent stable)".  Also: `needs=unzip` for onnxruntime -- UnZip is
in neither book (13.1, svn); "unzip: not in the BLFS book".
- git `ref=latest` / `ref=latest:<glob>`: _latest_tag() = newest STABLE
  tag (_is_stable_tag: a digit, no rc/alpha/beta/pre/preview/dev/
  snapshot/nightly at a separator; evtest-1.35 stays) by _release_key
  (all digit groups, then _vsort_key).  _stack_git_script resolves it
  (offline: the installed script's git_ref) and writes git_ref= plus
  git_follow=.  _stack_ref_stale: a following entry is never stale
  (build never updates).  _git_pkg_state: newer_tags are stable only (and
  within the glob); follow from the script, or from the stack entry when
  built at an old pin.  update <git pkg>: following + newer -> rewrites
  git_ref in the script and rebuilds.  Multi update (stack update) with
  --run now BUILDS the branch-moved and following-newer git packages
  (was: printed commands).  check-refs: latest -> resolves.
- tar `url=...{tag}...{version}...` (GitHub any URL, NuGet): _tar_latest,
  _tar_fill ({version} = tag minus a non-digit prefix); script records
  tar_tag=; _update_tar_packages: compare with installed tar_tag, rebuild,
  never edits the stack file (the old pin move made media.stack differ
  from shipped -> media.stack.new waited).
- Converted: every tag-pinned git entry (series-bound where an API is:
  sdl3* latest:release-3.*, wlroots latest:0.19.* (have= names
  wlroots-0.19.pc), sway latest:1.11*, libnice 0.1.*, libsrtp v2.*,
  webrtc-audio-processing v2.*, opencv 5.*); tar: yt-dlp, exfatprogs, jq,
  openvpn, openh264, onnxruntime.  Still pinned (no release index):
  dmidecode, libnftnl, dejavu-fonts, blfs-bootscripts (final); elogind is
  a book entry.
- lfs-phases: a .zip unpacks with unzip, else bsdtar, else python3 -m
  zipfile.  needs=unzip removed.

## 1.14.489 -- mountpoints names this system's swap line

First run on the user's system: made /mnt/data (the mountfs failure),
and "swap /swapfile: no such file".  The fstab is the old system's; lfs
put this system's swap file in /swap/swapfile (btrfs) and init.d/swapfile
(S41, F=/swap/swapfile) switches it on without needing fstab.  The
report now reads F= from init.d/swapfile and names the line to write:
`/swap/swapfile none swap noauto 0 0`.  Still never edits fstab.
Also seen: media.stack.new waiting on their system (their edit).

## 1.14.488 -- the manifest filter in batches; fstab's mount points

The user booted the new system.  Three things:

- "any chance to do that multicore? ... # tracked 1802 file(s) for
  'webkitgtk'".  The find was parallel already (_pfind); the wait was
  after it, in bash: per path a stat (root filter), then in
  _drop_other_packages_files a stat, an awk of setid.conf, a subshell
  (unprefix_pkg_user) and a grep of passwd.  Now: one `stat` per 512
  paths via xargs -P (one output file per batch: no interleaved lines),
  setid.conf read once into an assoc array, each owner name looked up
  once, symlink targets by `realpath -m` + one batched stat.  Same rules;
  2000 files: 16.3 s -> 1.2 s here.  The root-owned filter in cmd_build is
  one batched `stat -c '%u|%n'` + grep -vxF.
- Boot: S40mountfs exit 1 and "Activating all swap ... FAIL".  The fstab
  is the old system's (merge).  New `cfg mountpoints` (services.stack,
  stacks/mountpoints.sh, expect `--check`): makes every missing fstab
  mount point (root 755; inside a home the home's owner, each directory
  on the way too; never inside another fstab mount that is not mounted;
  never /proc /sys /dev /run), \040 unescaped.  Reports, never edits:
  a device that is not here (UUID/LABEL/PARTUUID//dev) on an auto entry
  without nofail, a type the kernel lacks, a swap FILE on an auto entry
  that lives on a later mount (S20 swap runs before S40 mountfs) or is
  missing.  lfs's own fstab line is noauto + init.d/swapfile at S41.
  The user's actual fstab was NOT seen; asked for it.
- Wi-Fi: `ifup wlan0` wants /etc/sysconfig/wpa_supplicant-wlan0.conf,
  which backup.conf never carried (only wpa_supplicant/*).  Added, and
  lfs-backup 1.3.8's SECRET_RE makes it 600.  The 25 files in
  wpa_supplicant/ still need the restore with --make-dirs (1.14.483) on
  the booted system.  Both ifconfig.wlan0 (theirs) and ifconfig.wlp194s0
  (net-wifi, written before ONBOOT=no) came up at boot.

## 1.14.487 -- one table, one set of words for the package lists

"i dont like the different list outputs ... list of all stacks, list of
the content of a stack (packages and versions and install status/update
status) ... unified over the scripts and commands... recheck".
packagemanager: _print_table (widths from content, dim UPPERCASE header,
STATE coloured by _STATE_COLOR) and one vocabulary: current, update
available, not installed, installed, newer than book, not in book, done,
not run.  Views: _book_view/_book_state, _git_view/_git_view_from_state,
_tar_view (pin from _url_version; latest from GitHub/NuGet), _entry_view.
- `stack show <name>`: its own view now (was the plan): KIND NAME
  INSTALLED AVAILABLE SOURCE STATE, git/tar asked in 8 threads,
  `--offline` skips that; counts + next commands under it; the "read
  from <book>" notes are held back while it runs (_QUIET_BOOK_NOTES).
- `stack list`: STACK DONE UPDATES DESCRIPTION; the description is the
  whole first sentence (_stack_description), cut to the terminal.
- the plan (`stack <name>`): same header and words ("done", not "done
  (stack cache)"; git/tar show tag/commit/release, not "yes").
- `list`: every package user with the stack show columns (offline);
  `git-status`, `stack status --full`, `service list`: the same printer.
- _git_found/_git_installed moved out of cmd_stack (_stack_entry_found,
  _stack_entry_installed) so the views share them.
- Hints say `stack build/update <name>` instead of the flag forms.
NOT unified yet (other tools, own layouts): lfs build-system list,
lfs-helper list/status, lfs-kernel list/status, lfs-backup list,
packagemanager books/overview.  Offered to the user.

## 1.14.486 -- dhcpcd from git

`stack system --status` on the user's chroot: "ERROR: 'dhcpcd' not
found" -- the development book they have no longer carries dhcpcd (the
svn book cached here from 2026-11-25 still had dhcpcd-10.5.2; 13.1 has no
SysV page).  network.stack: `git dhcpcd` from
github.com/NetworkConfiguration/dhcpcd at ref=v10.5.2 (newest tag), the
book page's configure line (--disable-privsep, --dbdir=/var/lib/dhcpcd,
--libexecdir=/usr/lib/dhcpcd, --runstatedir=/run), have=/usr/sbin/dhcpcd.
Verified here: clone + configure + make + make install DESTDIR from the tag.
make install keeps an existing /etc/dhcpcd.conf (src/Makefile tests -e).
The user's dhcpcd was built from the book earlier: the stack sees it
installed; `stack network --only dhcpcd --run` rebuilds it from git so
update tracks the tag.

## 1.14.485 -- stack verbs: list, show, status, build, update

"i need a command to update a stack and list all stacks available and
such things".  All of it existed as flags (`stack` alone, `stack <name>
--status`, `update --stack <name>`).  `stack <verb> <name>` now, the old
forms kept.  A stack FILE named like a verb wins.  main()'s parser is
_build_parser(), so `stack update` hands its words to update exactly as
typed ones (`--run`, `--yes`, `--select`).  _stack_targets now finds a
stack with _find_stack_file, like `stack` -- update --stack looked only in
/etc/pkgusr/stacks.  Footer of the list and the main help show the verbs.

## 1.14.484 -- onnxruntime 1.32.0, and update asks NuGet for the newest

"we are at 1.32 actually, but it would be best if we could easily pick
the newest".  vision.stack pins 1.32.0 (NuGet's newest stable on
2026-11-28; index.json lists 1.28.0-rc.1 etc. too).  `update` knew one
release URL, GitHub's: _NUGET_RE + _nuget_latest_version() read
api.nuget.org/v3-flatcontainer/<id>/index.json, newest version without a
'-'.  `packagemanager update onnxruntime` says what it would do; --run
builds and moves the pin (url= folder and file name, pkg=), .bak kept.
An index older than the pin is not an update.  Not tested against the
live index from here (the workspace cannot reach api.nuget.org; WebFetch
confirmed the {"versions": [...]} shape).

## 1.14.483 -- your cron jobs, sway folder and boot scripts; nothing on at boot

The user, after setup-system: "i dont want bluetooth nor wifi nor ssh by
default enabled", "the backup dose not get my cron scripts", "we forgot my
bg img", and init scripts of their own -- "ask to replace".

- **bootscripts.conf** has a 5th column, boot: bluez and openssh `no`.
  bootscripts.sh removes their S links (K links stay), writing the same
  record `packagemanager service <name> disable` keeps
  (/var/lib/pkgusr/services/<name>.links), so `service <name> enable`
  restores them exactly.  `bootscripts.sh --check` is cfg bootscripts'
  expect=: a reinstall that puts a link back makes the step run again.
  A 4-column line means yes.
- **net-wifi.conf ONBOOT=no** (default no when the line is missing: an old
  conf must not switch Wi-Fi on).  A file net-wifi wrote (MARKER) follows
  the setting, with a .bak; a file of yours is reported.  LFS's ifup checks
  ONBOOT only at boot (IN_BOOT), so `ifup <iface>` still works.
- **backup.conf**: [system:cron] /etc/cron.{hourly,daily,weekly,monthly}/*
  (only update-pki.sh was named -- gitsync stayed behind);
  `~/.config/sway` whole (the background image); [system:init]
  /etc/rc.d/init.d/* (power-perms moved there).  The user's old
  ~/.config/sway held ONLY backgroundImg.jpg -- no config; asked where
  their sway config lives (/etc/sway/config edited?).  NOT added yet.
- **Makefile**: backup.conf gets the stacks' rule -- .shipped/ record;
  unedited -> updated; no record and an older AI-modified version ->
  updated, old one .bak; else .new.  The host had kept every old list.
- **lfs-backup 1.3.7**: a restore --run records per archive what it
  compared (/var/lib/lfs-backup/<md5>.seen).  --missing-only offers a
  differing file it never saw as .new ("not seen before") -- it waited for
  its directory, or its section was skipped.  The old rule ("merged
  before") silently dropped e.g. a custom sshd_config that waited for
  /etc/ssh.  No record (archives restored by 1.3.6): the old rule.
  `--make-dirs`: one missing directory level, root 755, parent must exist,
  never under /boot (an unmounted ESP).
- **setup-system**: step 3 `--skip init` (init.d exists from the LFS build;
  root's bluetooth there would sit where blfs-bootscripts installs).  Step
  8 after a CLEAN 7: `--missing-only --make-dirs` (init included); after a
  failed 7: `--skip init`, no --make-dirs.  Then a merge (tty).
- Ownership in init.d (cfg_bootscripts / p_blfs-bootscripts / root) is the
  design: LFS bootscripts, BLFS bootscripts, files written by root config
  steps (power-perms, swapfile).  Explained, not changed.

## 1.14.482 -- iw is out again

"i dont understand why we have iw in a stack".  The user asked for it out
in 1.14.73 and it was removed; by 1.14.446 network.stack had
`book iw` again (a rewrite, no note, nobody asked).  Removed, `avoid iw`
in avoid.stack with the reason, and a suite block: no stack builds iw,
avoid names it, no tool calls `iw dev|reg|list|...`.  Nothing used it.
Already-installed copies: `packagemanager remove iw --purge --run`.

## 1.14.481 -- the onnxruntime outage is GitHub's, not the machine's

Comments only (vision.stack, suite block 479, the 480 note): since
2026-11-17 github.com answers 404 for microsoft/onnxruntime for everyone --
same from this workspace, while microsoft/vscode and opencv/opencv answer.
NuGet still lists Microsoft.ML.OnnxRuntime 1.31.1.  The user's last run
was still the 479 git entry (status table: "git onnxruntime"); 480's tar
entry needs `make install` on the host first.  Everything else in
system.stack built (141/143; vcam only waits for onnxruntime).

## 1.14.480 -- onnxruntime from NuGet

The source build (479) failed too: `git clone` of microsoft/onnxruntime
answered "Repository not found" / "Authentication failed".  CORRECTED in
1.14.481: not the user's machine -- the same from this workspace, and
widely reported: since 2026-11-17 github.com answers 404 for
microsoft/onnxruntime for everyone, no word from Microsoft or GitHub.  The
registries (NuGet, PyPI) stayed up.  vision.stack: `tar onnxruntime` from Microsoft's
official NuGet package (api.nuget.org, Microsoft.ML.OnnxRuntime 1.31.1,
saved as .zip, needs=unzip): runtimes/linux-x64/native/*.so* into
/opt/onnxruntime/lib, the C headers into /opt/onnxruntime/include, a
SONAME link when the library carries one -- the release-tarball layout vcam
reads.  The Arch source recipe stays as a comment.  Suite block 479 now
runs both phases on a fake package tree (cc-built .so with a SONAME).

## 1.14.479 -- onnxruntime from source

github.com answers 404 for onnxruntime's release downloads from the user's
machine (1.31.1 and 1.31.0, curl from the host too) although the release
page lists both.  vision.stack: `git onnxruntime ref=v1.31.1`, Arch's
onnxruntime-git recipe -- cmake -S cmake, clang when present, the MLAS
avx512 and flatbuffers -Werror seds (guarded), tests and python off,
prefix /opt/onnxruntime with CMAKE_INSTALL_LIBDIR=lib, headers linked
from include/onnxruntime/ up into include/ (the tarball layout vcam
reads), CMAKE_POLICY_VERSION_MINIMUM=3.5 for fetched deps under cmake 4.
Note: build= is split on `;` into lines -- `{ ...; }` and `for; do; done`
still parse (checked with bash -n on the generated script).

## 1.14.478 -- gdk-pixbuf could read no image

gtkmm3 (gparted) stopped in glib-compile-resources: "Couldn't recognize the
image file format" for a PNG.  The 13.1 book builds gdk-pixbuf with
png/gif/jpeg/tiff disabled and glycin (Recommended; Rust + bubblewrap,
never built) loading images -- so it read nothing, and every GTK3 icon
would fail the same way.  build-demos=false (1.14.477) did not help:
gtkmm 3.24's demos/gtk-demo still generates its resources.  machine.conf
[gdk-pixbuf] png/jpeg/gif = enabled; wayland.stack's gdk-pixbuf has an
expect= that writes a 1x1 PNG (printf octal) and loads it with
gdk-pixbuf-pixdata; lfs-helper's report names it.  opencv built (477).
onnxruntime still 404 from github.com.

## 1.14.477 -- opencv without FFmpeg 9; optional probes are not the failure

opencv 5.0.0 videoio reads AVCodec.pix_fmts/.supported_framerates, removed
in FFmpeg 9 (9.0.1 here): vision.stack builds it WITH_FFMPEG=OFF, no
tests/perf/examples, `&&` before the build.  The failure box led with numpy
and gtk+-2.0 (cmake optional probes): `_has_compile_error <log>` (a
compiler's file:line[:col]: error: line) now silences the missing-module and
missing-dependency hints (one "optional here" line instead) and stops
`_install_missing_dep`.  First-errors scan also matches ninja's `FAILED:` and
"Killed signal terminated".  gtkmm3 (for gparted) stopped in its demos with
no error line in the log: machine.conf [gtkmm3] build-demos/build-tests =
false (unconfirmed cause -- asked for the FAILED: lines).

## 1.14.476 -- m built in is fine; a shared ESP's dirs are not all the host's

`enable nftables` stopped the build: NETFILTER_XTABLES and NF_LOG_SYSLOG
asked =m came back =y (a built-in option selects them).  The read-back now
counts m->y as satisfied (`_cs_builtin`, noted).  The shared-ESP check
compared inodes, which on a bound/shared ESP is true for EVERY directory: it
called this tree's own NimGnu-dev "the directory the HOST boots from" and
asked on every run.  It now also needs `! _esp_dir_is_ours` (no
refind_linux.conf there boots this tree's root); message reworded.

## 1.14.475 -- nftables kernel group; parted without device-mapper

check net-wifi: iptables is nft, the kernel has neither nf_tables nor
legacy ip_tables (the HOST's too: its firewall rules fail today).  lfs-kernel
`enable nftables` (NF_TABLES=m + inet/ipv4/ipv6, NFT_COMPAT and the xt
matches rc.iptables uses); net-wifi names it.  parted: configure enables
device-mapper by default and stops without libdevmapper (LVM2, not built):
machine.conf [parted] configure_args = --disable-device-mapper.  opencv's
error was above the tail (parallel build) -- asked for the grep.  wpa conf
for wlp194s0: step 8 restores wpa_supplicant-wlan0.conf, then the check
prints the cp.

## 1.14.474 -- setup-system: step 8 runs after a failed step 7

Step 8 (restore --missing-only) only adds files whose directory the stacks
made -- the 25 Wi-Fi configs once wpa_supplicant exists.  A step 7 with
failures kept them out, and `check net-wifi` (one of the failures) looks for
them.  Step 8 now runs regardless; the stop names step 7 afterwards.

## 1.14.473 -- keep-going skips what needs a failed entry

`stack system` ended 138/143: net-wifi (check), gparted (parted), opencv,
onnxruntime (GitHub 404 on an asset that exists: 10.9 MB, uploaded
2026-10-26 -- not reproducible from here), vcam.  vcam was built after
opencv failed: its needs= did not name opencv/onnxruntime, and needs= was
not checked against the run's failures.  Now: a need in
`_stack_failed_earlier()` skips the entry ("skipped ... it needs X, which
failed earlier in this run").  vcam needs=ffmpeg,libpng,opencv,onnxruntime.
Logs for opencv, parted and net-wifi asked from the user.

## 1.14.472 -- after a reboot: ESP bound, ESP in kernel.local

After a host reboot setup-system stopped at step 6: no /boot/efi in the
chroot (it had been mounted by hand), and kernel.conf said NimGnu again (the
merge took the backup's).  lfs `_esp_bind(lfs)`: on chroot entry, bind the
host's ESP (session `esp`, default /boot/efi) to the same path inside;
`chroot unmount` removes it.  lfs-kernel reads `kernel.local` after
kernel.conf; the shared-ESP prompt writes ESP there (`_local_set_esp`); not in
backup.conf.  `_esp_name_bad` accepts a dir whose refind_linux.conf boots this
tree's root (`_esp_dir_is_ours`).  setup-system records its kernel install
(progress/setup-system.kernel), so a missing ESP does not redo step 6.

## 1.14.471 -- su refused root: /etc/pam.d/su missing

In setup-system step 7 every build after the services stack failed
"su: Authentication failure": su links PAM, /etc/pam.d/su was missing (what
removed it is NOT known -- asked the user for `ls -la /etc/pam.d`), PAM fell
back to `other` (deny).  shadow-pam stayed done: its expect= did not name su.
- expect= adds `! ldd su | grep libpam || test -f /etc/pam.d/su`;
- step 1: when `script configure` (through su) fails, `_run_configure_as_root`
  runs the script's configure_pkg as root (the hand-over line cut);
- step 2 refuses to rebuild shadow against PAM without su + system-auth;
- lfs-helper show_build_errors names a refused su and the one fix.

## 1.14.470 -- 469's svn lookup asked the default book; merge once

1.14.469 shipped the svn fallback with `_versions_for("svn")`: that takes a
FILE, so it read the default book again (the 1.14.461 preflight warning had
the same bug, silently).  `_svn_page_version(anchor)` resolves the file via
`_book_path_for("svn")`.  The test now stubs by file.  Reproduced against the
real books with BLFS_BOOK_FILE=13.1-systemd -- which surfaced a blfs bug:
offline, `blfs path svn` died (discover_dir's cached fallback has url None,
urlsplit(None) is bytes); resolve_book uses rec["filename"], ensure_book
returns a cached file when there is no url.

setup-system ran restore+merge on every call; after lfs-kernel set this
system's ESP, the re-run offered kernel.conf back with the host's ESP and
"take all" took it.  Steps 3-4 now run once per archive (md5 in
progress/setup-system.merged, written only after a merge with a tty);
step 8 is `lfs-backup restore --missing-only` (1.3.6: differing files are
counted, no .new).

## 1.14.469 -- a SysV-only page comes from the svn book

`stack system` refused its plan: dhcpcd NOT IN BOOK (the 13.1 systemd book
has no dhcpcd).  cmd_stack: a book entry with no from-book and no url that
the default book lacks and `_versions_for("svn")` has becomes from-book=svn
for the run (`_stack_book_map`, PM_STACK_BOOKS) and is listed once.  Entries
with url= keep the git fallback + preflight warning (1.14.461).

## 1.14.468 -- a new system's kernel: own ESP dir + refind_linux.conf

Shared-ESP stop in a chroot now asks (tty) for a name: `_esp_name_bad`
(one word; refuses a dir that holds vmlinuz*; vfat decides case), writes
ESP via `_conf_set_var`.  After install, in a chroot only:
`_write_refind_linux_conf "$ESP" /etc/fstab` (never overwrites), options
from `_root_options` (root=, ro, rootfstype, rootflags=subvol=); warns on
CONFIG_CMDLINE with root=.  lfs-backup 1.3.5 `own_tree`: /etc/pkgusr/*
creates its dirs.  lfs `_lfs_build_complete(lfs)` -> banner NEXT is
setup-system.

## 1.14.467 -- merge: take the backup for all the rest

lfs-backup 1.3.4 `merge`: answer `a` = take this one and every later one
(`_merge_take`, `all=1`).  Never in bulk: ALWAYS_NEW (account databases)
and /etc/fstab -- those are still shown and asked.

## 1.14.466 -- lfs-helper setup-system

"too complicated, i need one propper command."  `lfs-helper setup-system
[ARCHIVE] [--run]` runs the existing commands in order: build-all,
init-accounts, restore, merge, bootstrap, lfs-kernel --run, stack system
-k, restore + merge.  Done checks: every step built; init-accounts done +
root password + main user exists; bootstrap's table has six `ok`; lfs-kernel
verify.  Restore/merge/stack always run (idempotent).  Kernel before stacks
on purpose.  Merge is deferred without a terminal; accounts stop without
one.  lfs-backup 1.3.3: packagemanager.conf is key=value, not JSON.

## 1.14.465 -- lfs-backup 1.3.2: the first real restore

In the chroot, the dry run showed: [system] files recorded as package
accounts (rc.iptables p_dbus, update-pki.sh p_bluez, /etc/vimrc
p_bash-completion, refind.conf root:p_procps 770) restored BY NAME where
this tree had that package -- a package user editing a script root runs.
`is_pkg_account` (gecos `package *` or member of `install`) maps them to
root.  Missing parent directories of [system] files were created (vim92
before vim, /boot/efi unmounted): such files now wait (`nodir`, plan
state no-dir).  "no main user here" is one count.  main_user() also reads
packagemanager.conf and desktop-user.  THE OLD SYSTEM STILL HAS THOSE
OWNERS -- the user was told to check it.

## 1.14.464 -- the installed lfs did not know lfs-backup

`lfs run` refreshed five tools; `lfs-backup` in the chroot: command not
found.  /usr/bin/lfs has no Makefile beside it, so `_toolchain_scripts`
fell back to the literal tuple, which lacked lfs-backup (the lfs-kernel
miss again: the 1.14.122 test only checked two names in the fallback).
make install now writes `<prefix>/share/lfs-pkgusr/tools`; lfs reads the
Makefile, then that list, then `_TOOLS_FALLBACK`, which the suite holds
equal to TOOLS.

## 1.14.463 -- app accounts get sockets, not the session; system.stack

The old model: every shared account in `<pfx>_xdg-runtime` on the main
user's runtime dir (0750), wayland AND pipewire sockets g+rw for that
group, and XDG_RUNTIME_DIR pointed at the main user's dir.  So "slim"
reached pipewire (playback, microphone) like "full"; the dir was listable;
and the account had no writable runtime dir of its own.

Now:
- runtime dir 0710 (`<pfx>_xdg-runtime`: enter, not list);
- `<pfx>_share-display` on wayland-N; `<pfx>_share-audio` on pipewire-0,
  pulse/ (0710) and pulse/native; audio also = system `audio`, camera =
  system `video`;
- `packagemanager user setup|create --access display,audio,camera`
  (`slim`/`full`/`none` still read); app-users.conf `share` takes the list,
  an account gets the union of its lines; `none` leaves every session group
  (`_leave_session_groups`); a group named in `groups` is never dropped;
- the app account's own XDG_RUNTIME_DIR is /tmp/runtime-<account> (skel);
  the launcher passes WAYLAND_DISPLAY, PIPEWIRE_REMOTE, PULSE_SERVER as
  absolute paths, only for sockets that exist, in ONE `su -c` string;
- pipewire-0-manager, the sway IPC socket and the session bus: never shared;
- audio-start reruns xdg-runtime-share after starting a server;
- purge removes the socket groups too.

File handover: a launcher whose app has a bare `{}` copies each file
argument to /tmp/open-<account>/<random>/ (main user, group = account,
2750; file o-rwx) and passes the copy.  Copies older than a day go on the
next start.  Relative resources of a page are NOT copied.

system.stack: includes every stack once (avoid, sway, network, services,
apps, tools, diag, dev, vision); `cfg app-users` comes after the browser.
The kernel stays `lfs-kernel --run`.

backup.conf: + /etc/sysconfig/audio, ifconfig.*, /etc/acpi/lid.sh and
events, kernel-configs, stacks/*.conf, [system:build] (config.json, the
collector-group export), [system:app-homes] commented.  `lfs-backup create
--run` runs `lfs-helper export-groups` first (lfs-backup 1.3.1).

## 1.14.239 -- shadow stops at configure: --disable-logind

    checking for sd_session_get_remote_host in -lsystemd... no
    configure: error: libsystemd not found.  If logind integration is not
    required, disable it using the --disable-logind option.

shadow 4.20 auto-detects logind, and the book's page -- written for a
systemd host where libsystemd is simply present -- passes no switch either
way.  On this machine it stops.  configure names the flag itself, so:

    [shadow]
    configure_args = --disable-logind

Verified: the flag lands on the book's own `./configure` line.

This IS the case `book =` was built for -- a page whose COMMANDS do not
suit this machine -- but the 12.4 page would also mean shadow 4.18.0, and
one switch is cheaper than four versions back.  Recorded next to the setting.

**shadow was interrupted mid-build**, so on the machine:

    packagemanager update shadow --reinstall --regenerate --run --yes

`--regenerate` matters: machine.conf is applied when the script is written,
and the script on disk was written before that section existed.

## 1.14.240 -- `book` is for the tool, and it reached the build line

    meson setup -Dbook=/usr/share/blfs/books/BLFS-BOOK-12_4-nochunks.html ..
    ERROR: Unknown option: "book".

`[linux-pam] book = ...` says WHICH BOOK to read that package from.  It is
addressed to the tool, and every other key in a machine.conf section is a
BUILD option, so it went straight onto the meson line.  `jobs` and
`configure_args` were each popped out by hand; `book` was new and nobody
popped it.

A reserved SET now, so the next such key cannot leak the same way.
`_warn_unknown_meson_opts` could not have saved this: at script-generation
time the source is not unpacked, so there is no meson.options to check
against.

Asserted with a fixture carrying BOTH kinds in one section -- `book` must
not reach the build line, `jobs` must still become `ninja -j4`.

Two things visible in that script worth noting:

  * the override WORKS -- `required=('Shadow-4.18.0')`,
    `name_version='Linux-PAM-1.7.1'`, `pkgusr_book_mirror=.../12.4`: the
    whole page came from the older book, which is the design.
  * 1.14.238 said linux-pam does not need the override (13.1's page needs
    nothing from systemd to build, and `install` drops avoided packages by
    itself).  With this fixed, either choice now works; the newer page
    still means 1.7.2 instead of 1.7.1.

## 1.14.241 -- zathura and imv, and a package that was built and avoided

Neither is in the BLFS book, so they are `git` entries in **sway.stack**
(with the other applications, not media.stack -- media is the codec chain,
and a PDF viewer is not a codec).

CHECKED with git ls-remote, all four at once:

  * **girara, zathura, zathura-pdf-poppler share the tag 2026.07.18** --
    they are one project released together, and mixing tags is the usual way
    to end up with a zathura that cannot open a PDF.  The suite asserts one
    tag across the three.
  * **imv v4.3.0**; its repo answers on both exec64/imv and eXeC64/imv.

**zathura is three packages.** girara is its widget library, the core opens
no formats at all, and the backend is a separate plugin -- a zathura with no
plugin starts, shows a grey window and says nothing.  So the probe looks for
`/usr/lib/zathura/libpdf-poppler.so`, not for the binary.

**poppler left avoid.stack.**  It was there as libcupsfilters' child;
zathura's backend wants it, so it is a `book poppler` entry now.  mupdf
stays avoided -- it is the other backend and one is enough.

**And the check for that class found a real contradiction:** `avoid openssh`
was in avoid.stack while network.stack BUILT openssh with the install-sshd
bootscript.  Two files disagreeing about one package, and whichever a plan
saw first won.  Removed, and every stack is now checked for it.

One test bug fixed on the way: the accounts-before-openssh assertion
compared an AVOID entry (index 50) against a build entry (73) and called
the order wrong.  It filters to build entries now -- the cost of every
stack including the exclusions is that an index means nothing unless you
say which kind you mean.

## 1.14.242 -- cmake will not overwrite a symlink, and journald came back

**tiff.**  Round 1 of the repair worked -- `/usr/lib/pkgconfig/libtiff-4.pc
belongs to p_libtiff -- handing it to p_tiff` -- and the retry then died on

    file INSTALL cannot duplicate symlink ... at /usr/lib/libtiff.so.6
    because: File exists

Ownership was never the problem: cmake refuses to REPLACE a symlink at all,
so handing it over changes nothing.  It has to go.  The repair removes a
symlink owned by ANOTHER PACKAGE USER (never root's, and it says whose it
was) and lets the install create its own.

The extractor also had to grow: in the symlink message the paths are NOT
quoted, unlike `cannot copy file "A" to "B"`, which is why it saw nothing
and the round did nothing.

**p_libtiff AND p_tiff are the same upstream package** -- 12.4 titles the
page libtiff, 13.1 titles it tiff.  Two accounts, two copies of one
library, and whichever installed last owns every file.  Reported here, NOT
fixed: `packagemanager which-package /usr/lib/libtiff.so.6` says who holds
it today, and one of the two accounts should be retired deliberately.

**webkitgtk: `fatal error: systemd/sd-journal.h`** -- my regression.  The
machine's own conf had `ENABLE_JOURNALD_LOG = OFF`; the [webkitgtk] section
I shipped at 1.14.203 did not, so taking the shipped version dropped it and
webkit autodetected journald.  Nine thousand files in.  Restored, with
ENABLE_BUBBLEWRAP_SANDBOX = OFF beside it (also in the machine's conf and
also missing from mine).

When a shipped section replaces a hand-made one, every switch that is
missing from it is a switch silently turned back to its default.  `diff
machine.conf machine.conf.new` before taking one.

## 1.14.243 -- poppler's soft-mandatory deps, and bubblewrap confirmed

**ENABLE_BUBBLEWRAP_SANDBOX = OFF is in the shipped [webkitgtk] section**
(1.14.242, beside ENABLE_JOURNALD_LOG).  Both were restored in the same
edit; `grep -A9 '^\[webkitgtk\]' machine.conf` shows the pair.

**poppler stops at configure for nss, and would then stop twice more.**
cmake calls these "soft mandatory" -- absent, they fail the configure and
name the switch themselves:

    Could not find the 3.98 version of NSS3.  If you're not interested in
    the features it provides set the cmake ENABLE_NSS3 option to OFF

The point nobody had noticed: **nss, boost and gpgmepp are in avoid.stack
AS POPPLER'S CHILDREN** -- they were avoided because poppler was.  Promoting
poppler out of that list (1.14.241, for zathura's backend) brought all three
back into question, and each would have failed in turn, one long configure
apart.  They serve PDF signature verification and the splash backend;
zathura's poppler-glib backend needs none of it:

    [poppler]
    ENABLE_NSS3  = OFF      # OBSERVED -- the failure above
    ENABLE_GPGME = OFF      # ANTICIPATED, same avoid list, same mechanism
    ENABLE_BOOST = OFF      # ANTICIPATED

The comment marks which was seen and which was inferred, and the three
children STAY avoided -- turning the features off is the whole point.
Verified the switches reach the book's `cmake -D CMAKE_BUILD_TYPE=...` line
(it sits after `&&`, which 1.14.222 taught the merge to handle).

**The general rule worth carrying:** a package promoted out of avoid.stack
brings its avoided children back into question.  The suite now checks this
particular case; the pattern will recur the next time something is
promoted.

## 1.14.244 -- two invented values in one entry

Both mine, both from guessing instead of reading, and both caught by
machinery that was working correctly:

  * **`-Dsqlite=enabled`** stopped meson dead: `Unknown option: "sqlite"`.
    zathura has no such option.  Its meson.build takes sqlite
    unconditionally -- `dependency('sqlite3', version: '>=3.35.0')` -- and
    its only options are synctex, seccomp, landlock, manpages, tests-x11,
    tests-wayland and convert-icon.  Dropped; sqlite3 is already installed
    (p_sqlite).
  * **`have=/usr/lib/pkgconfig/girara-gtk3.pc`** made the stack refuse to
    record a girara that had installed perfectly:
        girara finished, but /usr/lib/pkgconfig/girara-gtk3.pc is still
        missing -- NOT recording it as done
    girara's meson.build says `pkg.generate(name: 'girara')`, so the file
    is **girara.pc**.  That message is the have= check doing its job on a
    wrong have=, which is the better failure of the two.

The pattern, three sessions running now (librice's four wrong guesses, the
zathura option, the girara filename): an entry's option names and installed
filenames must come from the source, and the source is one `git clone
--depth 1` away.  Asserted both, by the shape that was wrong.

(The run also reported `misplaced home: p_zathura is recorded at
/usr/src/p_zathura` and moved it to /usr/src/pkgusr/p_zathura by itself --
that check earning its keep.)

## 1.14.245 -- zathura also wants libxxhash

    Run-time dependency libxxhash found: NO (tried pkgconfig and cmake)
    meson.build:57:9: ERROR: Dependency "libxxhash" not found

The BLFS book mentions xxhash eight times and gives it **no page**, so the
entry is ours.  Checked in the checkout rather than guessed, for once
without a correction afterwards:

  * newest tag **v0.8.3**;
  * it ships `libxxhash.pc.in`, so the pkg-config module really is
    `libxxhash` -- the name meson asks for -- and `make install` runs
    `install_libxxhash.pc` among its targets;
  * a plain Makefile, no meson or cmake: `PREFIX` and `LIBDIR` are what it
    takes.

Placed at 143, between girara (142) and zathura (144); the suite fails if
either dependency lands after zathura.

Everything else in that run was right: girara `installed` with the
corrected have=, poppler `done` with the three ENABLE_*=OFF switches, and
poppler and openssh both gone from the "never built by this stack" line.

## 1.14.246 -- a book entry was recorded done without being checked

    pkg-config --list-all | grep -i poppler     -> nothing
    ...while the stack said:  book poppler  done (stack cache)

poppler was never installed, the stack believed it was, and every later run
skipped it -- so zathura-pdf-poppler kept failing on
`Dependency "poppler-glib" not found` for a dependency the plan was certain
it had.

The "is it actually there afterwards?" guard existed and covered **git and
tar only**.  A `book` entry went straight to `_stack_mark_done`.  Now every
kind answers the same question: git/tar by have=/prog=, book by the package
state that `verify` reads -- and an empty manifest is not an install.

Also asked for and added:

    [poppler]
    ENABLE_GLIB = ON

cmake autodetects the glib frontend, and that frontend is the entire reason
poppler is in this stack.  The thing a chain exists for should be asked
for, not inferred -- the gst-plugins-ugly `gpl` rule again.

### Why the dependency was not "pulled in"

It cannot be.  girara, xxhash, zathura and the backend are `git` entries,
and dependency resolution only works for `book` entries -- required= and
recommended= come from the book page.  A git entry has no page, so nothing
can know zathura needs girara.  That ordering is by hand in the stack file,
which is why the suite asserts it.

## 1.14.247 -- the fourth soft-mandatory switch, and how to stop guessing

    Could not find the 6.4 version of Qt6Core.  If you're not interested in
    the features it provides set the cmake ENABLE_QT6 option to OFF

`ENABLE_QT6 = OFF`.  qt6 is in avoid.stack and poppler's page passes only
`ENABLE_QT5=OFF`, because a BLFS system is expected to have qt6.

That is **four** of these found one configure at a time -- NSS3, then GPGME
and BOOST (guessed from the avoid list), now QT6 -- each a full cmake run
apart.  The list was never a guessing game: poppler's own CMakeLists names
every one, and on that machine the file is right there:

    grep -n find_soft_mandatory_package \
         /usr/src/pkgusr/p_poppler/src/poppler-*/CMakeLists.txt

That is in machine.conf beside the switches now, to be read once when
poppler moves version rather than rediscovered a configure at a time.  The
suite checks the four switches and that the grep is written down.

The general shape, for the next package like this: when a build names a
switch in its own error message, that switch has SIBLINGS, and the
mechanism that produced the message (here `find_soft_mandatory_package`) is
greppable in the source that is already unpacked.

## 1.14.248 -- `update` is a compound phase too

Asked whether there is a general problem with rebuilding the whole package.
There was:

    !! phase 'install' FAILED          <- the inner phase that failed
    /usr/share/gir-1.0 -> group nimgnu_gir (owner p_glib2, + p_poppler)
    # retrying poppler (phase update), round 1 ...
    unpacked into /usr/src/pkgusr/p_poppler/src/poppler-26.08.0
    -- The C compiler identification is GNU 15.2.0        <- from scratch

145 files were already installed and the grant had fixed the one thing that
was wrong.  The retry re-unpacked the tarball and re-ran cmake anyway.

`_retry_phase` mapped the inner failure for `all` and for nothing else, so
a failure inside `update` retried `update` -- and `update` re-unpacks.  Both
compound phases use the inner phase now; a single-phase run keeps its own
(1.14.209).

That is the third time this exact shape has cost a rebuild: 1.14.70 (foot,
seven rounds), 1.14.209 (the second round re-cloning), and now the compound
phase that was not in the list.  The rule: **whenever a retry picks a
phase, it picks the one that FAILED, and the log says which that was.**

The grant itself worked exactly as intended, and is worth noting because it
is the good half of that output: `/usr/share/gir-1.0 is owned by 'p_glib2'
-- asking rather than opening it to every package`, then a collector group
for the two of them.

## FIXED in 1.14.519 -- a skipped step leaves its privileged half live (poppler)

    make: *** No rule to make target 'install'.  Stop.
    !! phase 'install' FAILED (exit 2)     ...after 218 files installed fine

**Diagnosed, NOT fixed.**  Generated from the real book, poppler's install
phase comes out as:

    ninja install
    install -v -m755 -d /usr/share/doc/poppler-26.08.0 &&
    cp -vr ../glib/reference/html /usr/share/doc/poppler-26.08.0
    ## SKIPPED -- the book says: If you downloaded the additional encoding data package...
    # tar -xf ../../poppler-data-0.4.12.tar.gz &&
    # cd poppler-data-0.4.12
    make prefix=/usr install          <- LIVE

The book writes an optional step as a PAIR: an unprivileged block that
unpacks and `cd`s into a sub-package, then a `<pre class="root">` block that
installs it.  The guard comments out the first half and leaves the second
running -- so `make` runs in poppler's own ninja build directory, which has
no Makefile.  The tell is the `cd`: whatever follows a skipped block that
ends by changing directory runs in that directory or not at all.

I wrote that rule into both emitters (`extract_commands` and
`extract_commands_phased`) and **neither fired** -- the regenerated script
was byte-identical.  **1.14.262 found why: there is no third path.**  The
index cache was keyed on the book file and a hand-bumped CACHE_VERSION, so
the script was rendered from data the OLD code had extracted; the patches
never ran.  The cache key now includes blfs's build id.  The reverted rule
is probably right as written -- re-apply it and regenerate.  Both patches are REVERTED rather than shipped: code that
fails the one case it was written for is worse than an admitted bug, and
the next person needs the diagnosis, not my dead code.

Still reproducible from the rendered book (poppler-26.09.0, 1.14.262).
Where to start: re-apply the `cd` rule, then regenerate poppler --

    blfs --book-file <the 13.1 book> script poppler -o /tmp/x

-- and find which emitter actually appends `make prefix=/usr install`.

**Meanwhile, on the machine:** poppler IS installed (218 files, and
`ninja install` plus the doc copy both ran).  Delete that one line from the
script and finish:

    sed -i '/^make prefix=\/usr install$/d' /usr/src/pkgusr/p_poppler/install_Poppler-26.08.0
    lfs-helper build poppler --phase install --force
    pkg-config --modversion poppler-glib

Do NOT `--regenerate` poppler until this is fixed: it will put the line
back.

## 1.14.250 -- `home` was not in scope, so the marker was never written

    # tracked 218 file(s) for 'poppler'
    /usr/bin/lfs-helper: line 7345: home: unbound variable
    # poppler: done (all phases complete)

poppler installed.  The line between those two is mine: the
`.pkgusr-installed` marker from 1.14.236 reads `$home`, which is a local of
the INSTALL function and not of the one that prints "done (all phases
complete)".  Under `set -u` that aborted the block -- so the marker, the
entire point of 1.14.236, was never written for any package.

It resolves the home the way every other caller here does,
`pkgusr_home_for "$name"`, and only writes when install_last is really
there.  Asserted three ways: the old `$home` read must be gone, the
resolver must be used, and the marker must still sit within a few lines of
the success line.

Worth naming the shape: 1.14.236 was tested by calling the PREDICATE
(`gather_user().version` with and without a marker) and never by running
the code that writes it.  A test that exercises the reader and not the
writer proves half a feature.

## 1.14.251 -- application homes in /usr/src, and imv's missing DSO

    ls /usr/src/
    cfg  lfs-pkgusr  linux  p_mytools  pkgusr  u_browser-big  u_browser-mini  u_claude  u_test

**An application user is not a package user.**  `add_package_user` creates
the account -- it handles the uid range and the matching group -- and it
puts the home where PACKAGE homes go.  A package user's home is a build
tree; an application user's home holds a browser profile, a .config, a
Downloads directory.  It belongs in /home, which is also where the shared
links and the XDG skeleton expect it.

`_relocate_app_home` moves it with `usermod -m` (contents included) and
chmods 0750 -- but ONLY from the package tree, and only when the target
does not exist.  A home someone has already placed elsewhere is left alone
and said so.

For the four accounts already made:

    usermod -d /home/u_claude       -m u_claude       && chmod 0750 /home/u_claude
    usermod -d /home/u_browser-mini -m u_browser-mini && chmod 0750 /home/u_browser-mini
    usermod -d /home/u_browser-big  -m u_browser-big  && chmod 0750 /home/u_browser-big
    usermod -d /home/u_test         -m u_test         && chmod 0750 /home/u_test

**imv: `undefined reference to symbol 'ubrk_close_78' ... DSO missing from
command line`.**  icu splits its API across libicuuc (common), libicui18n
and libicuio; imv's meson names libicuio, calls into libicuuc, and links
with -Wl,--no-undefined -- so the indirect dependency is an error, not a
warning.  `-D c_link_args=-licuuc` names it.  Nothing is patched.

### (FIXED in 1.14.252 -- see above) shadow's install strips su's setuid bit

Named, not fixed, and it needs its own session: the LFS Shadow page sets
4711 on /usr/bin/su and the BLFS page does not, so a BLFS-driven reinstall
of shadow leaves su non-setuid -- and the same applies to passwd, chage,
gpasswd and newgrp.  `lfs-helper setid` records bits a PACKAGE USER was
refused; these are bits the SCRIPT never asks for, so there is nothing to
record.  What it wants is a declared list of required setuid/setgid files
(the accounts.conf shape), enforced after any install that touches them.
Until then, after any shadow install:

    ls -l /usr/bin/su /usr/bin/passwd /usr/bin/chage /usr/bin/gpasswd /usr/bin/newgrp
    chmod 4711 /usr/bin/su

## 1.14.252 -- pam then shadow, and the modes are FIXED not reported

Asked for both, and both were right.

**`cfg shadow-pam`, immediately after `book linux-pam` in services.stack.**
Installing PAM changes nothing on its own: until shadow is rebuilt against
it nothing reads /etc/pam.d, so `su - u_claude` kept asking for a password
however correct su_u_user was.  The book's Linux-PAM page ends with "You
should now reinstall the Shadow package"; that is now a step rather than a
sentence.  It checks its own effect with `ldd /usr/bin/su | grep libpam`,
and with no PAM installed it says so and does nothing.

**And the setuid bits are applied, not warned about.**  The rebuild strips
them -- the BLFS Shadow page never sets them, the LFS one does -- so the
very rebuild that makes PAM usable broke su.  Declared in
**stacks/setid.conf**:

    /usr/bin/su       | 4711 | root | -
    /usr/bin/passwd   | 4711 | root | -
    /usr/bin/chage    | 4711 | root | -
    /usr/bin/gpasswd  | 4711 | root | -
    /usr/bin/newgrp   | 4711 | root | -
    /usr/sbin/unix_chkpwd | 4755 | root | -

`-` in the group column KEEPS what is there, which is what was asked for:
the group stays p_shadow (ownership follows the installer in this system;
only the USER must be root for a setuid bit to mean root).  Result on a
test file: `4711 root:p_shadow`.

Two details that decide whether this works at all:

  * **chown CLEARS the setuid bit**, so chmod runs last.  The suite checks
    the line order, not just that both calls exist.
  * it reads the mode BACK afterwards -- a setuid bit that did not take is
    the entire failure this step exists to end.

`lfs-helper setid` is still the right tool for bits a build ASKED for and
was refused; these are bits no script ever asks for, which is why they need
declaring.

## 1.14.253 -- `pam_start: error 26` -- linked, with nothing to read

    su: pam_start: error 26

PAM_ABORT: there is no /etc/pam.d/su.  So the rebuild in 1.14.252 worked --
su links libpam now -- and left it worse than before, because a PAM-linked
su with no service file cannot fall back to anything.

`update` runs install.  It does NOT run configure, and those files are
written by the CONFIGURE phase: linux-pam's writes /etc/pam.d/system-auth,
system-account, system-session, system-password; shadow's writes
/etc/pam.d/su, login, passwd, chage and the rest.  Both were skipped by
every `update --reinstall` of either package.

`cfg shadow-pam` now checks for /etc/pam.d/su and /etc/pam.d/system-auth,
runs `packagemanager script configure linux-pam` and `... shadow` when they
are missing, and reads back that both files exist -- naming the error they
produce if they do not.

The general shape, worth keeping: **install and configure are different
phases, and a package whose configure writes system files is not finished
by an install.**  That is the third face of the same coin as
"/etc/pam.d/su_u_user is inert until shadow links pam" and "a rule on disk
is not a rule in force".

## 1.14.254 -- config BEFORE the rebuild (the window where nothing builds)

1.14.252/253 rebuilt shadow and THEN wrote /etc/pam.d.  Between those two
there is a state where su links libpam and has no service file -- and every
build in this system runs as its package user through `su - p_<pkg>`, so
that window is one where **nothing can be built**, including the configure
phases that would write the missing file:

    # packagemanager script configure linux-pam
    su: pam_start: error 26

Root's own su survives it because pam_rootok is sufficient -- which is why
`su - p_bash` still worked and reported the pam failure as `(Ignored)`.
That is the only reason this was recoverable.

So the step is reordered: **write the config, then rebuild.**  A run that
stops midway now leaves pam config and a non-pam su (harmless) rather than
a pam su and no config (nothing builds).  Asserted by LINE ORDER, not by
the presence of both calls.

One more bug in the same file: step 1 called `_pam_installed` forty lines
above where it was defined.  Under `set -u` that is a command that does not
exist yet, so the config would silently never have been written.  Both
helpers are defined before either step, and the suite checks that too.

### If it ever happens again

Root can write those files directly -- no su involved.  The contents are on
the book's Linux-PAM and Shadow pages; /etc/pam.d/su wants the `pam_exec.so
quiet /etc/pam.d/su_u_user` line FIRST, then pam_rootok, then pam_unix.

## 1.14.255 -- the noise on every build: package users have no shadow entry

    su: Authentication service cannot retrieve authentication info
    (Ignored)

Not cosmetic, because **every build in this system is a `su - p_<pkg>`**:
that line will now appear in every package build and every log.  pam_unix
reads /etc/shadow; `add_package_user` writes /etc/passwd and leaves no
shadow entry, so pam_unix cannot find the account.  It is "(Ignored)" only
because pam_rootok already succeeded for root -- for a non-root caller it is
a real failure.

`cfg shadow-pam` step 4 lists the accounts with no /etc/shadow entry, backs
up /etc/shadow, runs **pwconv** (shadow's own tool: it adds a locked entry
for every passwd entry that lacks one), and reads back whether they
appeared -- naming any that did not.

**UNVERIFIED:** detection, backup and read-back were exercised against a
fixture; `pwconv` itself was not, because it edits the real /etc/shadow and
there is no safe way to run that here.  The script says so where it runs it.
If pwconv turns out not to cover these accounts, the read-back names them
and the backup is beside the file.

### State after this session

pam config in place, `/usr/bin/su` links libpam, 6 setid files checked and
0 corrected (the bits were already right).  What remains is one test:

    su - u_browser-mini -c id

and, if that works, the home moves (`usermod -d /home/u_<n> -m u_<n>`) plus
`packagemanager stack services --only app-users --run` to recreate the
~/Shared links and the SHARED_* fragment against the new homes.

## 1.14.256 -- the shared directory was built under /usr/src too

    $ mkdir -p /usr/src/u_claude/Shared
    /home/n76310/Shared/Claude -> /usr/src/u_claude/Shared

The homes had been moved to /home with usermod, and the next
`cfg app-users` run rebuilt Shared in the package tree anyway.  Cause:
`appuser_home()` returned **BASE_DIR** -- so an application user's home,
its shared directory and its XDG profile link all defaulted to /usr/src.
1.14.251 moved the ACCOUNT's home and left three other places reading the
old default.

Two changes:

  * `appuser_home()` defaults to **/home** (still configurable as
    `appuser_home`).
  * `_app_home(u)` asks **passwd first**, then falls back -- so an account
    whose home has already been moved keeps it, which is exactly the case
    that failed.  The shared directory and the .bash_profile link both use
    it.

### STILL OPEN from the same output

  * **step 4 (pwconv) did not run.**  `shadow-pam` printed neither "every
    account has an /etc/shadow entry" nor the missing list, so the block was
    not reached -- and `su - p_bash` still says "cannot retrieve
    authentication info".  The installed script is the thing to check:
        grep -n pwconv /etc/pkgusr/stacks/shadow-pam.sh
    If that is empty, `make install` kept an older copy (it keeps a file you
    have edited, and says so).  If it is present, the guard above it
    (`[ -r /etc/passwd ] && [ -r /etc/shadow ]`) is what to instrument.
  * **/etc/pkgusr/skel-u_xdg/.bash_profile does not exist** on that
    machine, so the profile link fails with ENOENT for every account.  The
    file is in the zip under skel-u_xdg/; `make install` reported "kept your
    existing .bash_profile" for it, which cannot be true if the file is
    missing -- that message is worth distrusting.

### Corrective commands for the machine

    for u in u_claude u_browser-mini u_browser-big; do
      mkdir -p /home/$u/Shared && chown $u:$u /home/$u/Shared && chmod 2770 /home/$u/Shared
      cp -a /usr/src/$u/Shared/. /home/$u/Shared/ 2>/dev/null || true
      rm -f "/home/n76310/Shared/$(echo ${u#u_} | sed 's/^./\U&/')"
    done
    packagemanager stack services --only app-users --run     # relinks to /home

## 1.14.257 -- there is no /etc/shadow on this machine

    # ls -l /etc/shadow
    ls: cannot access '/etc/shadow': No such file or directory

That is the whole explanation for `su: Authentication service cannot
retrieve authentication info` on every package build: pam_unix reads
/etc/shadow and there is none, so it can look up NO account.  The passwords
live in /etc/passwd, the traditional way, which is what LFS leaves when
Shadow is built without PAM.

And my guard was `[ -r /etc/passwd ] && [ -r /etc/shadow ]` -- so the step
skipped in silence on precisely the system that needs it.  That is why the
earlier run printed nothing either way.

`pwconv` CREATES /etc/shadow from /etc/passwd, moving each hash out and
leaving `x` behind.  That changes how the machine authenticates, so the new
branch:

  * backs up **/etc/passwd** (the file that changes), not /etc/shadow;
  * requires `^root:` in BOTH files afterwards before calling it done;
  * chmods /etc/shadow 600 and reports the entry count;
  * on any failure restores passwd, removes the half-made shadow, and says
    nothing changed;
  * prints the undo by hand: `cp -p <backup> /etc/passwd && rm -f /etc/shadow`.

**CONFIRMED ON THE MACHINE.**  The rollback path was exercised here
(shadow absent, passwd restored); the SUCCESS path was then run for real:
pwconv created /etc/shadow, root survived, and

    # su - p_bash -c id
    uid=10006(p_bash) gid=10006(p_bash) groups=10006(p_bash),9999(install)

-- silent, no "cannot retrieve authentication info".  That line is gone
from every future build log.  The remaining `cannot set terminal process
group` / `no job control` pair on an interactive `su -` is unrelated to
pam -- and CONFIRMED on the machine: shadow 4.20's su calls setsid() for
the target shell when the CALLER IS ROOT and the kernel still allows legacy
TIOCSTI (`/proc/sys/dev/tty/legacy_tiocsti` not 0), so the user cannot push
keystrokes into root's terminal.  The shell gets its own session (SID = its
PID, TTY `?`), and bash has no job control.  Fix is the kernel's:
`dev.tty.legacy_tiocsti = 0` (sysctl) or CONFIG_LEGACY_TIOCSTI=n -- the
latter is in kernel.conf's CONFIG_SET since 1.14.277.

It is also worth asking whether this is wanted at all: the system works
today, and the only symptom is a noisy line on every build.  Converting to
shadow passwords is the conventional answer and PAM expects it -- but
"leave it alone" is a legitimate choice, and then the line is cosmetic.

### And the Shared layout is right now

    Claude       -> /home/u_claude/Shared
    Browser-mini -> /home/u_browser-mini/Shared
    Browser-big  -> /home/u_browser-big/Shared

with `.bash_profile already points at the XDG profile` for all three.  One
thing still open there: `/tmp/xdg-n76310 is group 'n76310', which is not a
shared group` -- the session-group half of --shared, which needs the sway
session up with a proper runtime group.

## 1.14.258 -- apply the setid bits, and four that were missing

Two things from shadow's install output.

**It printed nine chmod lines and walked away.**
`report_setid_requests` runs AS ROOT, immediately after the install -- the
one moment when the thing that is missing can simply be done.  It now calls
`cmd_setid --run` (which applies each recorded request and reads the mode
back) and reports what it DID.  Non-root callers still get the old advice,
because then it really is advice.  Same lesson as the PAM file's mode and
/etc/pam.d/su: warning about a one-line fix you are already privileged to
make is not help.

**And setid.conf declared five of shadow's nine.**  chfn, chsh, newgidmap
and newuidmap were missing -- read off that request list, not guessed.  Ten
lines now.

### On the other question: do shadow and pam each get the other's features?

**Shadow has to be built TWICE, and that is unavoidable.**  Their pages
require each other: Linux-PAM's page lists Shadow as required, and shadow
only gains PAM support if libpam exists when it configures.  So the order is

    1. shadow        (no PAM -- this is what the LFS build leaves)
    2. linux-pam     (needs shadow)
    3. shadow again  (now with PAM)  <- `cfg shadow-pam` does this

PAM itself does NOT need a second pass: nothing in its configure depends on
a feature shadow gains later.  So one rebuild, of shadow, in that order --
which is exactly what services.stack does, with `cfg shadow-pam`
immediately after `book linux-pam`.  The step checks `ldd /usr/bin/su |
grep libpam` rather than assuming, so a shadow that somehow already has it
is not rebuilt.

### Asked for and NOT built: a general post-install root file

The idea is right and the mechanism half exists (`.pkgusr-setid.requests`
is exactly this, for one kind of request).  A general
`$home/.pkgusr-root.post` run by root after a successful install would cover
setid bits, udev reloads, ldconfig, bootscript symlinks -- everything that
currently needs a named repair.

It is NOT implemented here because of one hard requirement: that file must
be **root-owned and unwritable by the package user**, and the runner must
verify that before executing a line of it.  A file inside the package
user's own home, written by root, that root later executes -- if the
package user can touch it, every package on this system has a root
escalation.  The verification (ownership, mode, no symlink, parent
directory not writable) is the feature, and it wants writing deliberately
rather than at the end of a long session.

## 1.14.259 -- root:p_shadow, and a backtick that ran a command

Both mine, both visible in that output.

**`root:root` threw away the package group.**  Only the USER has to be root
for a setuid bit to mean root; the group is how this system records which
package owns a file, which is the whole point of package users.
setid.conf already used `-` for exactly this -- the REQUEST path
(`cmd_setid --run`, which handles the bits a build asked for and was
refused) forced root.  It keeps the group the file already has now:

    /usr/bin/su is now 4755 root:p_shadow

**And the report printed twice, mid-sentence:**

    applied.  Setuid/setgid bits refused during the build ...
    ... every setid bit this system needs is in place lists anything still outstanding.

My success line said `` `lfs-helper setid` `` inside double quotes, so the
shell RAN it and pasted a whole second report into the middle of the
sentence.  Single quotes.  A backtick in a double-quoted string is a
command, not punctuation -- and this is the fourth time this session that
a quoting mistake produced output that looked like a tool bug.

Test-harness note in the same spirit: the first version of the group check
created its fixture as root, so root:root came out either way and the
assertion compared nothing.  It chgrps to a real non-root group first now.

## 1.14.260 -- two tables disagreeing, seventeen changes to the wrong answer

1.14.259 made the REQUEST path keep the group.  The output then read:

    /usr/bin/su is now 4755 root:p_shadow      <- request table
    ...
    /usr/bin/su is now 4755 root:root          <- "upstream" table, one line later
    Applied 17 change(s).

`cmd_setid` has TWO tables: the bits a build asked for and was refused, and
`_setid_known` -- what upstream installs, for packages whose request was
never recorded.  The second hard-coded `root` in its group column, so it
ran immediately after the first and undid it.  Nine files changed twice.

`-` in that column now means KEEP WHAT IS THERE, and the shadow rows use
it.  A file already at `4755 root:p_shadow` is recognised as correct and
skipped, so the two tables agree instead of fighting.

**A setGID entry keeps its NAMED group**, because there the group IS the
purpose: dbus-daemon-launch-helper must be group messagebus, fcrontab group
fcron.  That row is unchanged and asserted unchanged.

The general rule, now written in the table's own header: **for setuid, only
the owner matters and the group belongs to whoever installed the file; for
setgid, the group is the feature.**

## 1.14.261 -- the setid pass locked linux-pam out of its own file

    rm: cannot remove '/etc/pam.d/other': Permission denied
    /etc/pam.d -> already group nimgnu_bash-completion, and 'p_linux-pam' is a member
    # retrying linux-pam (phase install only -- the build is done), round 1 ...
    PermissionError: [Errno 1] Operation not permitted: '/usr/sbin/unix_chkpwd'

Round 1 was right and worked.  The second failure is one I created two
releases ago: **/usr/sbin is sticky**, so only a file's owner may unlink it
there.  linux-pam installs /usr/sbin/unix_chkpwd 4755, the post-install
setid pass chowns it to root -- which is exactly what a setuid bit needs --
and the next reinstall can no longer replace its own file.  EPERM, not
EACCES, which is why no permission repair recognised it.

Three parts to the fix, all in `_take_cmake_dest`:

  * **meson's wording**: `Operation not permitted: '<path>'` extracts the
    path.  cmake says `cannot copy file "A" to "B"`; python says this.
  * **the GATE learned it too** -- it only accepted cmake's phrasing, so the
    function returned before looking.  The same two-places-one-fact shape as
    1.14.222.
  * **root's files are still off limits, with one exception**: a path the
    package's OWN manifest claims.  That is the file it installed and we
    then gave to root; handing it back for the install is safe, and the
    setid pass re-applies the bit afterwards -- so the loop closes instead
    of alternating.  A root-owned file no manifest claims is left alone,
    which the suite checks with two files and one manifest.

The lesson is about the shape, not the file: **a repair that changes
ownership creates work for the next install of the same package.**  The
setid pass and this take-back are two halves of one cycle, and either alone
is a bug.

## 1.14.320 -- the stacks, reorganised: wayland / sway / apps

Asked to recheck every stack for naming and fit, and to take sway and its
tooling out of the Wayland base.  sway.stack was 477 lines answering four
questions at once.  Now:

    wayland.stack   kernel check, dbus/elogind, the audio floor (alsa-lib,
                    ffmpeg), llvm/glvnd/mesa, wayland, GTK4 + libsoup3, git,
                    seatd, libdisplay-info, wlroots.  Nothing sway-specific.
    media.stack     unchanged (codecs, gstreamer, WebRTC, webkitgtk, mpv,
                    yt-dlp).
    sway.stack      `include wayland`, `include media`, then the audio
                    server (after media, so pipewire finds gstreamer), SDL3,
                    scdoc, sway, swaybg, grim/slurp/swayidle, wl-clipboard,
                    wf-recorder, light, foot (+tllist, fcft), fonts, and the
                    user's own programs (minibrowser, swbr, swov, swas) and
                    sway-session.  `stack sway --run` is still the whole
                    desktop.
    apps.stack      poppler, girara, xxhash, zathura, zathura-pdf-poppler,
                    imv -- programs, not the desktop.
    tools.stack     translate-shell, and jq (moved from sway.stack).

Every entry was carried over by slicing the file at its comment markers, so
the comments travel with their entries; a script compared the entry lists
before and after (none lost, none doubled).  One order change, on purpose:
`book git` now comes before media.stack's git entries (libnice, libsrtp,
...) instead of after them.

On a built machine nothing is rebuilt: `stack sway`'s progress file is keyed
by the stack you run, so its cached entries stay cached; `stack apps` and
`stack tools` have no progress file yet and re-judge their entries, which
are installed and skipped.

Tests: every check that looked for an ENTRY in sway.stack now reads all five
desktop files in build order ($_DESKTOP_STACK, built in the preamble); a new
block checks the includes, the placement of key entries, and that no entry
is written in two stacks.  The expect= "thin probe" heuristic now accepts
`pkg-config --exists` (it flagged librice and xxhash once it saw them).
Full suite: the same failures as before the split, minus two.

Reviewed and left alone: network (fits), services (see NEXT-TASK -- its name
undersells it), dev, diag, vision, avoid.

## 1.14.319 -- tools.stack, with translate-shell

A new stack for "the small programs you type": nothing boots with them and
nothing depends on them, so none of the other stacks is the right answer.
First entry: translate-shell (`trans`) v0.9.7.1, the newest tag.  Built and
installed here with the entry's own two commands (`make` is gawk writing one
script; `make PREFIX=/usr install` copies it and the man page).  needs=curl:
it fetches with curl and returns nothing without it.  expect= only tests the
file -- `trans -V` went to the network and hung in the sandbox.

## 1.14.318 -- scdoc

grim stopped on `Program 'scdoc' not found`.  1.14.316 asked grim, slurp
and swayidle for man pages on the assumption that scdoc was present because
sway's own line asks for them -- it was not on the machine.  scdoc 1.11.5
(SLFS's version, from git.sr.ht) is now a git entry in sway.stack, before
sway, so a replay meets it in order.  Not built here: sr.ht is not reachable
from this sandbox and no mirror carries the tag.

## 1.14.317 -- needs= by the package's name, not only the book's anchor

grim's `needs=libjpeg-turbo` stopped the stack: the book files
libjpeg-turbo-3.2.0 under the anchor `libjpeg`, so the name found no page
and the stack tried to INSTALL a package that was installed.  The stack
now says `libjpeg`, and `_resolve_need` maps a name that is not an anchor
but matches exactly one page's own package name (version string minus the
version) to that page -- and says so.  Ambiguous or unknown names are used
as given and fail as before.

## 1.14.316 -- grim, slurp, swayidle

Three git entries in sway.stack after swaybg, refs checked: grim v1.5.0 from
gitlab.freedesktop.org (the SLFS page's source; the GitHub mirror stopped at
v1.4.0 in 2022), slurp v1.5.0 and swayidle v1.9.0 from GitHub.  Options
asked for rather than autodetected: grim jpeg + man pages, slurp man pages.
swayidle is built -Dlogind=disabled: sway takes its seat from seatd-<user>,
so there is no logind session for that half to talk to; the timeouts work
without it.

## 1.14.315 -- the shared DATA lives in /home/Shared, and app homes are 0700

1.14.312 moved only the LINKS to a hub; the data stayed in
<account home>/Shared.  Reaching it went through the account's home, which
therefore had to be group-readable (0750) -- and the main user is in every
account's group, so it could read each account's browser profile and
cookies.  Pointed out from the machine, with the fix: put the real
directory in /home/Shared and link from the home.

  * /home/Shared/<Name> is the directory (2770 u_<name>:u_<name>); the
    hub is root:<main> 0775.  `shared_hub=` still moves it.
  * The account's own ~/Shared is a link to it, so `--download-dir
    ~/Shared` in app-users.conf means the same thing.  The main user's
    ~/Shared links to /home/Shared.
  * Application homes are 0700 now.
  * Data is never moved by the tools: a ~/Shared with files in it is left,
    and the one-line mv is printed.  The machine was migrated by hand, with
    commands given in the conversation, as asked.
  * `user delete`: the account's hub directory is removed when empty and
    kept (with a note) when not -- it is no longer inside the archived home.
  * 1.14.312's argument against /home ("a directory there looks like a
    home") was about a hub of links; a hub holding the one shared thing is
    what lets every home be private, which outweighs it.

## 1.14.314 -- `book hatchling` was not "make sure it is there"

1.14.312 put `book hatchling` in front of yt-dlp, as its build backend.  On
the machine hatchling 1.28.0 was already installed, and the entry still
planned a chain from the book -- vcs_versioning first, which stopped on
`packaging>=26.2` (installed: older) -- so the stack ended at "0 of 2 done"
and yt-dlp never started.  A dependency that every python build on the
machine already needed is not a stack entry; if it is ever missing the
build says `BackendUnavailable: Cannot import 'hatchling.build'`, which
lfs-helper already maps to its page.  Removed.

Not fixed here, noted: a plan that includes a package whose INSTALLED
dependency is too old (vcs_versioning wants packaging >= 26.2) does not put
that dependency's update in front of it.

## 1.14.313 -- the machine's own files, adopted

The machine sent its current app-users.conf, machine.conf, sway-session.sh
and install_mytools.  The last two were identical to what ships.  The first
two differed only by what the machine had added -- a `git` and a `discord`
account, and `USE_GTK4 = ON` under [webkitgtk] -- so those are now in the
shipped copies, byte for byte.  Why it matters: `make install` updates a
stack file only while the installed copy matches the last one it shipped;
an edited file is kept and the new one parked as `.new`.  With the two
identical, the next install records them as ours again and later fixes
arrive without a manual merge.

Also: block 121 had failed since 1.14.307 -- its checks still looked for
the "left alone" wording that release replaced with a real answer (branch
moved? newer tag?).  They check the new wording now.

## 1.14.312 -- the shared hub is a system path; yt-dlp

**The hub.**  The links to every shared directory lived in the main user's
~/Shared.  Asked to move them "where a package could reach them too", maybe
/home/Shared.  They are now in ONE hub, `/home/shared_user/Shared` by
default -- beside the u_* homes they point into -- and ~/Shared is a link to
it, so nothing typed changes.  `packagemanager config --shared-hub DIR`
moves it.  Not /home/Shared: /home holds homes, and a directory there that
is not one looks like an account to anything that lists /home.

  * root owns the hub, your login's group may add a link by hand (0775).
  * The move takes only links; a file of yours in ~/Shared keeps it a
    directory, and says so.  Re-running is a no-op.
  * The SHARED_* variables come from the hub, so every account sees the
    same set.  Before, each login enumerated its OWN $HOME/Shared -- and in
    an app account that is its data directory, so u_claude got one SHARED_*
    variable per FILE it had downloaded.
  * PKGUSR_SYS_SHARED names the hub.  app-users.sh asks the tool for it
    rather than reading that variable, which the running shell inherited
    from before the move.
  * cfg app-users' expect= now fails while ~/Shared is still a real
    directory, so the step re-runs once on this machine and does the move.

What the hub does NOT change: who may open a directory.  Each is still 2770
u_<name>:u_<name>, and a program runs as whoever STARTS it, never as the
package user that owns its file -- so your own programs already reach
everything your login can.  Only a daemon running under its own account
needs a membership, and that is `usermod -aG u_<name> <account>`, or a
collector group (`sysgroup create` / `make-group-dir` / `sysgroup add`) for
a directory several accounts share.

**yt-dlp** in media.stack, from upstream's release tarball (not a BLFS
page).  The release asset, not the git tree: the wheel's shared-data names
the man page, README.txt and the completions, which are generated at release
time, and hatchling stops on the first one missing.  Built here with the
book's wheel recipe; `yt-dlp --version` answers 2026.08.19.  Pinned, with
the two lines to change when YouTube breaks it.  (A `book hatchling` line
before it was removed again in 1.14.314.)

## 1.14.311 -- --clean deleted current files, and its repair had not run since 1.14.16

    packagemanager update webkitgtk --run --clean      # all green
    jsc/jsc.h:29:10: fatal error: jsc/JSCOptions.h: No such file or directory

`packagemanager script install webkitgtk` fixed it, which was the clue: the
files were missing, not wrong.

  * --clean calls a file an orphan when it is in the old pkg.lst and older
    than the install.  **"Older" is not "no longer installed":** CMake's
    install skips a file whose content has not changed ("-- Up-to-date:"),
    so webkitgtk's unchanged jsc headers kept their old date.  meson and
    `install -p` do the same with timestamps.
  * The code knew -- it re-ran the install step afterwards "to restore
    current files".  That step ran `bash ~/install_<account>`, the copy
    1.14.16 stopped writing, with stdout and stderr sent to /dev/null and
    the exit status ignored.  It failed on `No such file or directory` for
    every --clean since, where nobody could see it.

Now nothing is deleted on the mtime test's word alone.  Candidates are
renamed aside in place (`<file>.pkgusr-clean`, one rename, nothing copied),
the install step runs through the same door as `script install`
(`lfs-helper build --phase install`, logged, exit checked), and then: what
it put back is current and kept; what it did not is removed; **if it fails,
every file is put back and the clean is reported as not done.**  A ledger
survives an interruption and is undone at the next clean.

Tested: an unchanged "header" the reinstall re-creates is kept, a real
orphan goes, no `.pkgusr-clean` litter; a failing reinstall puts both back
untouched and leaves no ledger; and the reapply is checked to log, to return
its status, and to use the versioned script.

## 1.14.310 -- who INSTALLED it, not who holds it

Reported from the machine a THIRD time, and this time with the evidence that
finally named the mechanism:

    find /usr/sbin -user p_webkitgtk
    /usr/sbin/iptables -> xtables-nft-multi        (six links, Sep 12 12:56)
    grep iptables /usr/src/pkgusr/p_webkitgtk/pkg.lst
    /usr/sbin/iptables
    /usr/sbin/iptables-restore
    /usr/sbin/iptables-save

Those links were made by `cfg iptables-nft` on a different day.  1.14.308
guarded the ownership sweep and the damage came back anyway, because the
sweep was not the one doing it.  **The lease was.**

  * A build manifest is built BY TIME WINDOW: everything newer than the
    build stamp.  A webkitgtk build runs for hours, so whatever root wrote
    in those hours -- `cfg shadow-pam` touching /usr/bin/su, `cfg
    iptables-nft` making six links -- landed in `webkitgtk.files`.
  * Before an install phase, `lease_files` reads that manifest and hands
    the package everything in it that someone else owns.  Its guard for
    root's files had two doors, and **"the file carries a setid bit" was
    one of them, with no lock on it**: any package whose manifest named
    /usr/bin/su was given it.  `chown` then cleared the setuid bit, which
    is why the file came back as `p_webkitgtk 0711` every time.  The user
    was mid-rebuild each time they looked: the lease is held for the whole
    phase.
  * `lease_settle` decides whether the package keeps a leased file by
    `cmp`.  **For a symlink that test can never say "unchanged":** `cp -a`
    copies a relative link as a relative link, so the copy in the lease
    directory dangles, `cmp` cannot open it, and the failed compare reads
    as "the phase rewrote it".  Every leased symlink was kept.  That is the
    six iptables links, and pkg.lst then recorded them because pkg.lst is
    an owner scan.
  * And it was self-sustaining.  The manifest fed the lease, the lease made
    the package the owner, and the manifest filter -- which asks who owns
    the file NOW -- saw the owner's own file and kept it.  So the same
    damage repeated on every rebuild.

So both answers to the question asked ("did we do something wrong with the
pkg list, or is there an error in the scripts?") are yes, and they are the
same fault: **nothing anywhere asked who INSTALLS a file, only who holds it,
and that was the thing that had gone wrong.**  Two facts that do not depend
on current ownership now decide it:

  * `setid.conf` gained a 5th column, the package that installs the file
    (`/usr/bin/su | 4711 | root | - | shadow`).  shadow may reclaim its own
    su; nobody else may borrow it, and a line with no package is leased to
    nobody.  The old three-column readers are unaffected -- the group is
    still field 4.
  * **A symlink belongs to whoever owns its target.**  Applied in
    `lease_settle` (compared with `readlink`, as `lease_restore` already
    did), in the ownership sweep, and in the manifest filter.

### Repairing a machine that already went through those doors

    packagemanager disown --all            # what it would hand back
    packagemanager disown --all --run      # hand it back
    lfs-helper setid --run                 # put the setuid bits back

`disown` is `reclaim` in the other direction: `reclaim` pushes ownership
towards pkg.lst, which is right when a package lost files and wrong when the
RECORD is what went bad.  It hands back only what the two rules above prove
is not the package's, restores the mode from setid.conf (the chown that took
the file cleared it), and strikes the paths from pkg.lst **and** from the
build manifest -- because leaving them in pkg.lst means `update webkitgtk
--clean` would delete the iptables links, and leaving them in the manifest
re-arms the lease on the next build.

Tested: the lease fixture gained a setuid file setid.conf gives to another
package (not leased), one with no package column (not leased), a relative
symlink the phase did not touch (given back) and one it repointed (kept);
the manifest filter dropping both kinds; and `disown` end to end on real
files and real accounts -- dry run changes nothing, the setuid file goes
back to root at 4711, the link goes to the owner of its target, the
package's own file is left alone, and both records come out clean.

## 1.14.309 -- turning the machine off is a membership, and nothing re-checked it

Asked what a good way is for the desktop user to poweroff and reboot, and at
which step.  The answer was already built -- `cfg power` in services.stack --
and it had the same weakness as everything else that sets a mode:

  * halt, poweroff and reboot become 4550 root:<collector>_power.  Setuid root
    so they can do the job, executable only by the group so not everyone may:
    the privilege is a MEMBERSHIP, which is the same shape as seatd-<user> and
    su_u_user.  The desktop user is added to that group; a package user owns
    files, never identity.
  * /sys/power/state and /sys/power/disk are made fresh at every boot, so the
    step also writes /etc/rc.d/init.d/power-perms and links it into rcS.d.
    udev cannot do this: a sysfs attribute has no uevent, so no rule ever
    fires for it.
  * **The entry had no `expect=`.**  Once cached it was never looked at again
    -- and these are exactly the modes that vanish quietly: a sysvinit rebuild
    reinstalls halt without the setuid bit, and a chown clears it as a side
    effect the kernel never reports (1.14.308, on su).  It now re-checks the
    group, `4550 root:<group>` on halt, and the boot script, on every run.
  * setid.conf says why those three are NOT in it: the group's name is
    configured, so a `| root | -` line would keep whatever group the file
    happens to carry -- p_sysvinit on a machine where `cfg power` never ran,
    which would hand shutdown to whoever builds sysvinit.  One place knows the
    group, and it is the step.

Answering the question directly: the step is `cfg power`, it belongs in
services.stack after the desktop user exists and after /etc/rc.d/init.d does,
and it is already there.  Running it again is free:

    packagemanager stack services --only power --run

Tested: the expect= read back out of the stack file and checked as valid shell,
and asserted to test the mode, the owner and the boot script; power.sh still
setting 4550 and still re-applying /sys/power/state at boot.

## 1.14.308 -- chown destroys a setuid bit, and su was root's

    ls -ald /bin/su
    -rwx--x--x 1 p_webkitgtk p_webkitgtk 169952 Sep 15 12:43 /bin/su

Reported from the machine, for the SECOND time.  One command explains both
halves: the kernel clears setuid and setgid on chown, so a single
`chown p_webkitgtk /usr/bin/su` changes the owner AND removes the bit that
makes su work.  Nothing warns, and nothing in the file says what it used to
be.

How the sweep reached su at all: ownership is attributed BY TIME WINDOW --
every file newer than the build stamp -- and a webkitgtk build runs for hours.
Anything that touched su in that window (`lfs-helper setid`, a shadow
reinstall, `cfg shadow-pam`) made it newer than the stamp.  It is root-owned,
and the loop's own comment says "files owned by root are fair game (the
temporary system's)".  For /usr/src that is true.  For /usr/bin/su it is the
opposite of true.

Two defects, one symptom:

  * **The root-owned rule was applied in one of the two places that needed
    it.**  The manifest already drops root-owned paths when the phase ran AS
    the package user -- a package user cannot have written a root-owned file,
    so whatever is root's now was not its doing.  The chown loop walked the
    RAW lists again and took exactly the files the manifest had refused.
  * **A setuid or setgid file is never the sweep's to take**, whoever ran the
    phase and whatever the time window says.  Those modes are the system's,
    declared in setid.conf, and a chown silently destroys them.  The sweep now
    skips any file with a mode of the form [1-7][0-7][0-7][0-7] and says so.

Also, because it turned every update into a keypress: `pm-install` asked
"check that p_imv is the right account" on every run.  That is a FIRST-INSTALL
question -- a typo in the account name scatters a package across the wrong
home -- and it is worth nothing on an update, where the account exists and
already owns the package's files.  It is now asked only when there is no
pkg.lst and no .pkgusr-installed for that account.  A prompt people press
through has stopped protecting anything.

ON THE MACHINE: `packagemanager stack services --only shadow-pam --run` is the
repair -- its expect= is exactly `test -u /usr/bin/su && stat -c %U = root`,
which is why it can see the damage.  By hand it is
`chown root:root /usr/bin/su && chmod 4711 /usr/bin/su`.  Worth a look for
others:  `find / -xdev -perm /6000 ! -user root -ls`.

Tested: the mode test against 4711, 2755, 6755 (skipped) and 0711, 0755
(taken); both guards asserted in the source; setid.conf still declaring su as
4711 root; and the prompt's decision against an installed package (silent), an
account with nothing recorded (asks) and no account at all (asks).

## 1.14.307 -- "updating from its repo" for a package with nothing to update to

    packagemanager update imv
    imv: git package -- updating from its repo.
    Dry run -- to proceed, re-run with --run

Everything there is correct -- `--run` is the missing word, as with every
command here that changes the system -- and it still does not answer the
question the person is asking, which is "will this get me anything?".  imv is
pinned to v4.3.0 and v4.3.0 is the newest tag exec64/imv has: the rebuild
produces the commit that is already installed.  The command works, does
exactly what it says, and changes nothing.

`update <git-pkg>` now says which of the three it is, before the dry-run line:

    imv: pinned to tag v4.3.0, which is the newest released -- this rebuilds
         the same commit
    zz:  pinned to tag v4.1.0; v4.3.0 is out
         a rebuild stays on v4.1.0.  To move it:
           packagemanager git-ref zz v4.3.0 --run
    sway: master moved 4e2a1b3 -> 9c7f0aa (12 commit(s)) -- this brings it in

`--no-git-check` skips the remote when there is no network.

Tested against the real exec64/imv (newest tag -> "rebuilds the same commit")
and a copy pinned to v4.1.0 (-> names v4.3.0 and the command to take it).

## 1.14.306 -- "phased" means it ends in the runner

    packagemanager update imv
    imv: git script isn't phased -- it won't fetch/rebuild cleanly.
    Regenerate it with:  packagemanager template imv --git <repo-url>

The script was perfectly current -- format v17, build_pkg, install_pkg, and
`. "${PKGUSR_LIB:-lfs-phases}" && pkgusr_run "$@"` at the end.  The test asked
whether it defines `unpack_pkg`, which is the RARE OVERRIDE that replaces the
built-in unpack entirely.  A correct script does not define it: the runner's
own unpack is what clones git.  So every properly phased git package was told
its script was broken.

The advice was worse than the warning.  `template --git` rewrites the file,
and imv's build_pkg carries `-D c_link_args=-licuuc` -- a fix found once and
not written down anywhere else.  Following the suggestion would have deleted
it and the next build would have failed at link time for a reason nobody
would connect to this message.

  * `_is_phased_script()` asks what actually matters: does it END IN THE
    RUNNER (`pkgusr_run`, PKGUSR_LIB/lfs-phases, or the `### phases:` header)?
    That is the thing that makes fetch, resume and single-phase re-runs work.
  * When a script really is unphased, the message now says what a phased one
    looks like, and warns that `template` does not keep the build commands --
    write it to a new file and move them across.

Tested: the machine's own imv script (recognised as phased), an old-style
script that clones inline (not phased), and the whole path end to end against
the REAL repository -- `git-status` on imv reports "tag, nothing newer
released", which is true: v4.3.0 is the newest tag exec64/imv has.

## 1.14.305 -- a branch is not a point in time

Asked whether `update` could follow a git package that tracks master, and
show the releases for one pinned to a tag.  The first half was not a missing
feature, it was a bug:

  * **`git checkout master` does not move the branch.**  The unpack phase
    fetches (`git fetch --all --tags --prune`) and then checks the ref out --
    and on an existing clone git answers "Already on 'master'" and stays
    exactly where it was.  So a package pinned to a branch fetched the new
    commits, rebuilt the OLD ones, installed them and reported success, for
    ever.  It now asks the repository what kind of ref it has: a remote
    branch is taken with `checkout -B <ref> origin/<ref>` and says what moved
    (`master: b21bd64 -> 6429c4b (3 new commit(s))`); a tag or a commit is
    checked out DETACHED, because that is what it is and it must not move;
    with no ref at all it follows origin's own default branch.
  * **`packagemanager git-status [pkg]`** -- for each git package: the ref,
    what kind it is *according to the remote* (guessing from the string is
    how a tag called `main` goes wrong), the local and remote commits, how
    far behind, and for a tag-pinned package every newer tag.  `--local-only`
    skips the network.
  * **`packagemanager git-ref <pkg> [<ref>]`** -- with no ref it lists the
    remote's branches and tags with the current one marked; with one it
    rewrites `git_ref=` in the install script (backup kept, dry run unless
    `--run`), refuses a ref the remote does not have, and NAMES THE STACK
    FILE that also carries it -- editing only the script is undone by the
    next stack run.
  * `update`'s "N packages follow GIT -- left alone" now answers the question
    instead of restating it: which are behind their branch (with the command
    to rebuild), which are pinned to a tag that has been superseded (with the
    command to move), and `--no-git-check` for no network.

Tested against two real repositories built in the fixture: one package
following a branch that gained a commit (reported as moved, old -> new sha),
one pinned to 2.0.0 with 2.1.0/2.2.0/2.3.0 released (all three offered,
newest suggested); `git-ref` listing, dry-run rewrite, and a refusal for a
ref the remote does not have (rc 1).  The branch bug itself is reproduced in
the suite: plain `checkout` leaves the clone where it was, `checkout -B`
moves it.

## 1.14.304 -- a library something still links against is not an orphan

From the machine: `pkg-config --modversion webkitgtk-6.0` said 2.50.5 while
the package said 2.52.5.  Not a failed install -- the dates tell the story:

    libwebkitgtk-6.0.so.4.13.8   Sep 13    the GTK4 port  (2.50.5)
    libwebkit2gtk-4.1.so.0.21.9  Sep 15    the GTK3 port  (2.52.5)

The rebuild switched PORTS.  The 6.0 files are old-version files this package
still owns and the new version never rewrote -- which is exactly what
`update --clean` deletes, and anything built against libwebkitgtk-6.0.so.4
would have broken on the spot, with no warning and no way back but a rebuild.

A package-user system records who INSTALLED every file and nothing about who
USES one.  `ldd` answers it for one file; nothing answered it for a library.

  * **`packagemanager used-by <package|soname|path>`** -- every ELF that
    records that soname in DT_NEEDED, grouped by the package user that owns
    it.  grep first (a soname is a literal string in .dynstr, so grep over
    /usr/lib is seconds), then readelf only on the hits, because the same
    string also appears in scripts, .la files and other libraries' rpaths.
    The SONAME is READ from the library (libwebkitgtk-6.0.so.4), not guessed
    from the file name (libwebkitgtk-6.0.so.4.13.8).
  * **`--clean` now asks that question before it deletes.**  A library still
    recorded by a file another package owns is KEPT, the packages are named,
    and the rebuild command is printed; the symlinks that point at it are kept
    with it, or the soname it is found by disappears anyway.  A library
    nothing links against is swept as before.  Files of the package being
    cleaned do not count -- they go with it.
  * `_needed_by`'s scan directories were a DEFAULT ARGUMENT, bound at import
    and therefore impossible to override -- which is how the first test of it
    appeared to find nothing. Resolved at call time now.

Tested for real, not by grep: gcc builds a library with a soname and a
consumer that records it, the consumer is chowned to another account, and
`_orphan_sweep` is run twice -- with the consumer present (library KEPT, no
files removed) and with it gone (both files swept).  That fixture is now a
block in the suite, and skips itself where there is no gcc.

## 1.14.303 -- the suite could not run, so nothing it guards was guarded

Asked "anything that needs fixing?", so the suite was run instead of guessed
at.  It could not run at all, and had not been able to for some time.  Five
things, in the order they were found:

  * **`lfs` would not start on Python 3.11.**  One f-string reused its own
    quote character inside the braces (`f"...{f(lfs, "progress", ...)}"`),
    which is legal only from 3.12.  `lfs` is the ONE tool that runs on the
    HOST, where Python is whatever the distribution ships -- Debian 12 is
    3.11 -- so it did not misbehave there, it refused to start, with a
    SyntaxError pointing at a debug print.  It also took the whole suite with
    it: the preamble builds a real package through a generated script, so
    every block downstream failed.  That one line was 12 of the failures in
    the first block run.
  * **The cleanup trap ate the tally.**  `trap cleanup EXIT` is inherited by
    every subshell, and the suite runs blocks inside `( )` and `$( )`
    constantly; the first one to exit removed $T and the counter directory
    out from under the run.  Every later `ok()` printed a shell error instead
    of counting, and the final line read `PASS:   FAIL:   SKIP:  (final)` --
    a suite that reports nothing, which is worse than one that reports a
    wrong number.  `$$` is the same in a subshell, `$BASHPID` is not; the
    trap now returns unless it is the shell that set it.  Counters also moved
    to a name nothing globs for and are recreated on write.
  * **The launcher test had drifted from the launcher.**  It neutralised `su`
    with `sed '/^exec su - /'`, which assumed one ending; since 1.14.295 the
    `exec su` is indented inside an `if` and there is a second path through
    `script`, so the sed matched neither and the REAL su ran ("user u_a does
    not exist").  It now stubs `su` first in PATH, which tests whatever shape
    the launcher has, and asserts the two contracts that were added without
    tests: a pty when there is no terminal, and a `{url}` default page.
  * **Every stack file said 1.14.292 while the tools said 1.14.302.**  The
    suite asserts they match ("they ship as one artifact, so they carry one
    number") and had been unable to say so for ten releases.  Stamped -- and
    `make stamp` now does it from `lfs --version`, because a rule only a human
    remembers is a rule that drifts.
  * **avoid.stack carried debris from the split out of sway.stack**: a second
    `# stack-version:` line under a `# sway.stack -- a working Sway desktop`
    header halfway down the file, and two orphaned section markers ("# 9. the
    nimbin2 family", "# 10. wire the session together") with nothing after
    them.  All comments, all inert, all misleading to read.

After: **751 PASS / 80 FAIL / 1 SKIP**, with a final line that prints.  The 80
are this container, not the tools -- it is not a package-user system, so the
/usr/lib/pkgusr wrappers, the book and the chroot blocks have nothing to test
against.  `make check` on the machine is the number that counts.

STILL BROKEN, not fixed here: `--only` / `--from` generate a subset script
that can cut a here-document in half ("here-document at line 667 delimited by
end-of-file") and lose helpers a previous block defined (`detail: command not
found`).  The documented limitation is that a block may need what an earlier
one computed; a truncated here-doc is a bug in the extractor.  Until it is
fixed, a selection can report failures a full run does not.

## 1.14.302 -- dev.stack: gdb

Asked for plainly: "we need gdb in a stack".  None of the six fitted.  Every
stack here answers one question -- services = what starts at boot, network =
how the machine gets an address, sway = the desktop, diag = is the GPU doing
what I think, media = what plays, vision = computer vision -- and a debugger
is none of them.  Putting it in the nearest one is how a stack stops meaning
anything.

  * **stacks/dev.stack**: `book gdb expect="test -x /usr/bin/gdb"`, and the
    question it answers is "the program crashed and I want to know why".
    Nothing depends on it, so it is safe to build last and safe not to build
    at all -- the other reason it is not in a stack the desktop needs.
  * gdb's only "required" dependency in the book is the python module `six`,
    and that is for gdb's own scripting at runtime; the rest of the list
    (guile, doxygen, valgrind, rustc, SystemTap) is for gdb's test suite.
    The build line comes from the book page, so nothing is repeated in the
    stack.
  * The file says out loud that strace, ltrace and valgrind are the obvious
    neighbours and are NOT there: an entry in a stack is a package built on
    every replay of it, so they wait to be asked for.
  * BUILD.md runs it after services.

Tested: the file through _parse_stack_file -- `include avoid` pulls in all 78
exclusions and the one real entry parses as book/gdb with its probe.  NOT
tested: the build itself (this box has no BLFS book).

## 1.14.301 -- `packagemanager service`, and an exit code that was thrown away

Asked for after `cfg bootscripts` installed sshd: a way to see what services
there are and to start one without enabling it.  SysV has always kept those
two apart -- the init script starts it, the rc<N>.d links decide whether boot
does -- and nothing here made that easy to use.

    packagemanager service                      # all of them, at boot, running
    packagemanager service sshd start           # now, enabled or not
    packagemanager service sshd enable|disable  # boot only
    packagemanager service start sshd           # either order reads naturally

  * list: `at boot` (yes / other runlevel / no), `running` (asked of each
    script, LSB exit code), and which runlevels.  `functions`, `rc` and
    `template` are not services and are not listed -- listing them invites
    starting them.  `--quick` skips the running column.
  * start says "not enabled at boot -- starting it anyway" rather than
    refusing.  That was the point of the request.
  * **disable records the links it removed** in /var/lib/pkgusr/services, so
    enable restores exactly those.  The priority number (S30, S26) comes from
    the blfs-bootscripts Makefile and is the one thing that cannot be worked
    out again; with no record, the number comes from a surviving K link and
    the runlevels from the script's own `Default-Start:` header.  disable
    removes only the S links and says it has not stopped anything.
  * It also lists /lib/services/* separately -- run by ifup, never on their
    own, named by SERVICE= in ifconfig.<iface>.  Not saying so is how "dhcpcd
    is installed and nothing runs it" happens.
  * **main() threw away every command's return value**, so packagemanager
    exited 0 whatever happened -- including `service <name> status` on a
    stopped service, which is the one command people put in an `if`.  A
    non-zero int now becomes the exit status; anything else is unchanged.

Tested against a built fake /etc/rc.d (three scripts with INIT INFO headers,
one running, one not, one unlinked, plus a `functions` file): list; start on a
disabled service; enable from nothing (header runlevels, priority 50, seven
links); disable then enable (record written, K links untouched, links restored
identically); reversed word order; an unknown name; and the exit codes 0 / 3 /
1 / 0 for running, stopped, missing and list.  NOT tested: a real boot.

## 1.14.300 -- the build tree is one level deeper than the home

`cfg bootscripts` from 1.14.299 said

    !! no unpacked blfs-bootscripts tree under /usr/src

on a machine where it was right there.  lfs-phases builds in BUILD_ROOT,
which is `$HOME/src` whenever the package user has one, so the tree is
/usr/src/p_blfs-bootscripts/**src**/blfs-bootscripts-<date>.  The step looked
in the home and in the base, never a level deeper, and then told the reader to
unpack something that already existed -- the worst kind of error message, the
one that sends you to redo work that is done.

  * Four patterns now, newest wins: `<base>/*/src/`, `<base>/*/`, `<base>/`
    and the sources directory.  Then a `find` bounded at depth 4 for a layout
    nobody thought of.
  * **The tarball is enough.**  A build tree can be cleaned away and these
    targets only copy files, so with no tree at all the step unpacks
    blfs-bootscripts-*.tar.* from $LFS_SOURCES_DIR (/sources) into a
    temporary directory, installs from there, and removes it on exit (trap).
    It says that those files land owned by root rather than by the package
    user, because that is the one thing this path does differently.
  * When it really finds nothing it now prints WHERE IT LOOKED, so the next
    failure is diagnosable instead of another guess.

Tested: the real layout (<home>/src/blfs-bootscripts-*, found and installed
from), and the tarball fallback with the tree deleted (unpacked, installed,
temp directory gone afterwards).

## 1.14.299 -- a package and the thing that starts it come from different tarballs

"dhcpcd does not start at boot; did we forget its init script?"  There is no
init script to forget: BLFS ships no /etc/rc.d/init.d/dhcpcd at all.  The only
target is install-service-dhcpcd (/lib/services/dhcpcd), which services.stack
already installs, and that script is started by nothing on its own -- the LFS
`network` script reads /etc/sysconfig/ifconfig.<iface> at boot and hands each
interface to the service ITS file names.  With no such file the machine comes
up with dhcpcd installed, its service script in place, and no address.
`lfs config network dhcp` writes no interface files on purpose, and nothing
else wrote one either.

  * **stacks/bootscripts.conf** -- the services.stack install= list as a
    MAPPING: `package | proof | targets | creates`.  proof and creates take
    several comma-separated alternatives (a daemon that moved between /sbin
    and /usr/sbin is still installed; /lib/services and /usr/lib/services are
    the same service).
  * **cfg bootscripts** installs the targets whose package IS here and whose
    script is NOT, skipping packages that are absent (an init script for
    something uninstalled is a symlink in rc?.d that fails at boot), and then
    **checks the disk rather than make's exit status** -- a target that
    prints nothing and installs nothing is the failure that matters.  make
    runs as the tree's owner, so the files keep saying which package user
    installed them, with root as a fallback that says so.
  * The same step writes /etc/sysconfig/ifconfig.<iface> for a WIRED
    interface that has none: ONBOOT, IFACE, SERVICE=dhcpcd, DHCP_START/STOP.
    That file holds no secret, which is exactly why it can be written here --
    a wireless one needs an SSID and a key, so those are still left to
    `check net-wifi`, which prints the file to paste.
  * The entry carries `expect=`, re-checked when cached, so a package
    installed later is noticed on the next run instead of on the next boot.

Tested: a fake bootscripts tree with three targets, one package installed,
one absent and one target that lies (prints success, installs nothing) -- the
absent package skipped, the two real ones installed, the liar caught by the
after-check and the step exiting 1; a second run changing nothing; the
interface file written for eth0, wlan0 left to net-wifi, and an existing file
naming another service left alone.  NOT tested: a real blfs-bootscripts
Makefile, and a boot.

## 1.14.298 -- we wrote the file that unsets the locale

The i18n.sh on the machine was not BLFS's.  It was OURS --
`lfs-helper install_shell_startup_files`, which wrote:

    # Locale.  Set LANG here (e.g. en_US.UTF-8); an unset LANG means the C
    # locale, which is a choice, not an accident.
    if [ -z "${LANG:-}" ] && command -v locale >/dev/null 2>&1; then
        : # export LANG=en_US.UTF-8
    fi

The export is commented out, and the comment argues that this is deliberate.
It is not a choice anyone makes: nothing else on the system sets LANG either,
so every machine built with these tools sits in the C locale until a terminal
complains, and the only repair is to hand-edit a generated file.  The three
previous releases chased this through /etc/profile and BLFS's own placeholder
without ever looking at who wrote the file.

  * lfs-helper writes an i18n.sh that reads /etc/locale.conf -- the file LFS
    uses and the one `cfg shell-env` now writes from `lfs config locale`.  It
    carries `# written by lfs-helper`, and with no locale.conf it does
    nothing, exactly as before.  `_write_if_absent` still keeps an existing
    file, so this only helps new systems.
  * shell-env.sh therefore recognises all THREE writers of that file as ours
    to replace when it produces no LANG: its own marker, `# written by
    lfs-helper`, the book's `Begin /etc/profile.d/i18n.sh`, and -- for
    machines already built -- the commented-out line `: # export LANG=`
    itself.  A file nobody here wrote is still left alone and reported.
  * The replacement keeps `LESSCHARSET=utf-8`, which lfs-helper's version set
    and less(1) reads instead of the locale.

Tested: shell-env against a byte-for-byte copy of the machine's i18n.sh
(recognised, backed up, replaced, LESSCHARSET kept, LANG then set from the
locale.conf it had just written), and lfs-helper's new fragment sourced in an
empty environment with a locale.conf present (LANG set, rc 0) and absent
(nothing, rc 0).

## 1.14.297 -- i18n.sh was already there, and /etc/profile.d belongs to nobody

1.14.296 would not have fixed the machine it was written for.  `ls
/etc/profile.d` showed i18n.sh already present (root, Sep 4, from the BLFS
page) -- so "exists and is not ours, left alone" would have been the whole of
it, and $LANG would still have been empty.  The file was never the problem:
it does `. /etc/locale.conf`, and /etc/locale.conf did not exist.

  * **i18n.sh is judged by what it produces, not by who wrote it.**  It is
    sourced in an empty environment (TERM=xterm, because both the LFS and
    BLFS versions hard-code C.UTF-8 when TERM=linux) and the LANG that comes
    out is compared with the one this machine should have.  Right -> left
    alone, whoever wrote it.  Wrong, and it carries the book's header ->
    backed up and replaced.  Wrong and hand-written -> left alone and
    reported.  locale.conf is written FIRST, so the book's own file usually
    starts working and is never touched.
  * **Root writes it, root owns it.**  /etc/profile.d/pkgusr-system.sh was
    owned by p_gstreamer10: `env --system` opens the existing file for
    writing, which keeps its owner, and it was first created inside a build
    window.  A package owning a file no package installed is wrong on a
    package-user system, and every login shell sources that directory --
    whoever may write there runs code as everyone who logs in.  `env
    --system`, shell-env.sh (dircolors, bashrc, locale.conf, i18n.sh) and
    app-users.sh (shared-dirs.sh, xdg-runtime-share.sh, /usr/bin/xdg-runtime-share)
    now re-assert root:root on every run, as the PAM file already did.
  * **/etc/profile.d joins SHARED_DIR_PATTERNS.**  rust, bash-completion,
    gettext and the book's own config pages each drop ONE file in it, so the
    first package to create it owned it -- p_libnice here -- and every later
    package had to be granted it by hand.
  * Permissions there are right as they are: /etc/profile SOURCES these
    files (`. $script`), it does not execute them, so 644 is correct and +x
    would mean nothing.  Contrast /etc/pam.d/su_u_user, which pam_exec really
    does run and which app-users forces to 755.

Tested: the locale block against a stock BLFS i18n.sh with no locale.conf
(writes locale.conf, leaves the script alone -- the machine's own case), an
i18n.sh that yields nothing with locale.conf present (backed up, replaced),
and a hand-written one (left alone, reported); is_shared_dir on
/etc/profile.d with and without a trailing slash.  NOT tested: the chowns on
a system where the files are really owned by a package user.

## 1.14.296 -- nobody set $LANG

    warning: foot: 'C' is not a UTF-8 locale, falling back to 'C.UTF-8'

Nothing was built wrong.  LFS's own /etc/profile reads /etc/locale.conf, but
BLFS's "The Bash Shell Startup Files" page REPLACES /etc/profile with one that
reads /etc/profile.d/*.sh instead -- and i18n.sh, the piece of that page which
exports LANG, is a separate block, easy to walk past.  Take that page (this
machine did: its /etc/bashrc is the BLFS one) and the locale quietly falls back
to C.  `lfs config locale` was set, and nothing after the chroot ever read it.

  * shell-env.sh -- the step that exists because that page is config and no
    package stack runs it -- now also does the locale, and writes BOTH files,
    so it works whichever /etc/profile is installed: /etc/locale.conf
    (`LANG=`) and /etc/profile.d/i18n.sh (sources it, exports LANG, and
    LC_ALL when set).
  * The locale is taken, in order, from $LFS_LOCALE, /etc/locale.conf,
    `locale` in /usr/share/lfs/config.json (what `lfs config locale` wrote),
    then en_US.UTF-8, then C.UTF-8 -- and only if `locale -a` really has it.
    **A name is not a locale until glibc has built it**: locale.conf may name
    one nobody generated, which looks exactly like setting nothing.  That is
    reported with the localedef line to fix it, as glibc's package user --
    the locale archive is glibc's, and root would leave root's files in it.
  * An existing /etc/locale.conf is never rewritten; a hand-written i18n.sh
    is left alone.  A non-UTF-8 choice is reported, not overridden.
  * services.stack gives `cfg shell-env` an `expect=` -- /etc/bashrc,
    /etc/locale.conf and i18n.sh.  Without it a machine that ran this step
    before the locale was part of it stays `done (stack cache)` for ever and
    the terminal keeps complaining with nothing to say why.

Tested: the locale block with a de_DE.UTF-8 asked for and not installed (it
says so, names the localedef line, falls back), run twice (second run changes
nothing), the generated i18n.sh sourced in a shell with LANG unset (sets it,
returns 0), and a hand-written i18n.sh left alone; the expect= expression run
as the stack runs it.  NOT tested: a real login, and a machine that has
de_DE.UTF-8.

## 1.14.295 -- a menu entry has no terminal, and su wants one

Three from the machine after 1.14.294: the .desktop entries did nothing, the
/etc/bashrc hook refused to apply, and /root filled with tarballs of homes
that held nothing.

  * **The launcher now allocates a pty when there is no tty.**  Run from a
    terminal, `~/bin/reddit` worked; clicked in the menu it did nothing --
    `su` fails without a terminal and its message goes to a stderr nobody
    reads.  The old hand-made entry worked around it with
    `Exec=script -c 'reddit' /dev/null`, which is the same fix in the wrong
    place: every entry had to remember it.  The launcher now branches on
    `[ -t 0 ] && [ -t 1 ]` -- `exec su` as before with a terminal, otherwise
    `script -qec "$(printf '%q ' su ...)" /dev/null`, which gives su a pty,
    sends the typescript to /dev/null and returns the program's own exit
    status.  A non-zero status with no terminal to print to is passed to
    `notify-send` when it exists.
  * **Menu entries get `Categories=`** -- Network;WebBrowser; for the
    browsers, AudioVideo;Video;Player; for mpv, Utility; otherwise.  Without
    one an entry is "Other" at best and invisible at worst.
  * **/etc/bashrc is recognised by `# Begin /etc/bashrc`**, its first line in
    both the BLFS file and the one shell-env.sh writes.  1.14.294 looked only
    for shell-env.sh's own line, so a machine carrying the BLFS file got the
    line printed and the variables stayed unreachable from a terminal.  One
    line is appended, after a backup, starting with a newline -- the file on
    this machine ends `# End /etc/bashrcCK=$(tput setaf 0)`, which is what an
    append without one leaves behind.
  * **No archive for a home that was never used.**  The tarball exists for a
    browser profile -- logins, cookies, history, downloads, which
    `userdel -r` would take with it.  A home holding only the .bash_profile
    symlink these tools made and an empty Shared has none of that, so
    `_home_is_untouched` skips it: a purge of fourteen fresh accounts now
    leaves nothing in /root.  When archives ARE kept, purge ends by saying
    how many, how to look inside one and how to drop them.

Tested: the launcher with and without a terminal, su replaced by a printer
that reports whether it got a tty (no tty -> wrapped in script, su sees a
tty; tty -> exec su direct), arguments and the default page surviving the
extra quoting, and a failing su's exit status coming back out; the archive
skip against an untouched home and one with a .mozilla in it, dry and real;
the bashrc hook against a BLFS-style file, twice (appends once, backs up
once).  NOT tested: a real su from a real menu.

## 1.14.294 -- the variables were right and invisible; simpleicons dropped OpenAI

From the machine after 1.14.293 ran clean: `~/Shared` held the ten new links,
`shared-dirs.sh` was correct, and `$SHARED_<TAB>` still offered only
BROWSER_BIG, BROWSER_MINI, CLAUDE -- the three from the login BEFORE the
change.

  * **/etc/profile.d is read by LOGIN shells.**  A terminal opened inside
    sway is not one: it reads ~/.bashrc and shows whatever the session
    inherited at login.  The step now also sources the fragment from
    /etc/bashrc -- the file every interactive shell reads, and the one
    shell-env.sh writes, recognised by its `Based on the BLFS "Bash Shell
    Startup Files" page` line.  Anything else is left alone with the line
    printed.  `APP_USERS_BASHRC` overrides the path for testing.
  * **The fragment now takes variables away too.**  An account removed after
    login left `SHARED_X` in the environment pointing at nothing, inherited
    by every shell the session started -- so a correct removal looked like it
    had failed.  It drops every `SHARED_*` whose directory is gone (`env` +
    sed + `eval`, POSIX, tested under dash) before exporting what is there,
    and is safe to source again at any time: `. /etc/profile.d/shared-dirs.sh`
    refreshes a running shell.
  * **simpleicons.org has dropped `openai` and `grok`** (confirmed: both 404
    in the upstream repo, `claude` still there).  That is why chatgpt, nrwgpt
    and grok got no icon.  Those three lines now carry Wikimedia URLs in the
    stable `Special:FilePath/<File.svg>` form.
  * **`#RRGGBB` at the end of the icon field** paints a one-colour SVG after
    it is fetched (`_recolor_svg`): fills in attributes and in `style=`,
    `fill="none"` left alone, a root `fill` added when there is none.  It
    replaces simpleicons' `/slug/colour` service, which cannot help for a
    brand it no longer carries -- nrwgpt is the ChatGPT mark in sky blue.
    The `.from` stamp records URL+colour, so changing only the colour
    refetches.
  * A launcher that is not ours is still left alone, but now says
    `rm <path> and run this again` -- launchers from an older version are not
    recognised either, so "left alone" had quietly kept the OLD behaviour (no
    default page, no --app-id) on chatgpt, nrwgpt, grok, mercury, deepseek
    and youtube.

Tested: the fragment under bash and dash with a dead variable, a moved one
and a dangling link (dead dropped, moved corrected, dangling skipped); the
/etc/bashrc hook against a shell-env.sh file and a foreign one; `_recolor_svg`
on a real simple-icons file and on one with attribute, `style=` and `none`
fills; the launcher suite re-run unchanged.  NOT tested: the Wikimedia
downloads (this machine cannot reach them).

## 1.14.293 -- undoing the application accounts, and a default page per launcher

Three things the last release left half-done: removal stopped at the account,
a search launcher with nothing typed landed on an empty search page, and the
conf did not say which window is which.

  * `packagemanager user purge [--run] [--yes] [--keep-home] [--no-archive]
    [--accounts a,b] [--conf F]`: the whole undo.  Every account in
    app-users.conf, plus **strays** -- accounts with the user prefix whose
    home is under `appuser_home` but whose line is gone (exactly
    u_browser-mini/u_browser-big after the layout change) -- each through
    `user delete`, so each home is archived to /root first.  Then what no
    per-account command could remove because the next account still needed
    it: dead ~/Shared links, the hub and the icon dir when empty,
    /etc/profile.d/shared-dirs.sh, /etc/profile.d/xdg-runtime-share.sh,
    /usr/bin/xdg-runtime-share (each only if it carries the app-users
    marker), /etc/pam.d/su_u_user, the `pam_exec` line in /etc/pam.d/su
    (backup first), appuser_home when empty, and the session group last.
    Kept on purpose: the /root archives and app-users.conf.
  * `user delete` now removes **every dangling link** in ~/Shared, not only
    the ones pointing into this home.  A home moved after the link was made
    (usermod -d, or the move to /home/shared_user) left the link behind, and
    shared-dirs.sh enumerates that directory -- which is why
    `$SHARED_BROWSER_MINI` outlived the account.  Both commands end by
    naming the SHARED_* variables an already-open shell still has, and the
    `unset` for them: that file is read at LOGIN.
  * `cfg app-users` takes a shared directory away again: a line changed to
    `dir=no` has its ~/Shared/<Name> link removed when the target is empty
    or dangling, and is reported, not touched, when it still holds files.
  * Launcher templates take a default: `...?q={https://www.reddit.com/}`.
    With something typed it is the search; with nothing typed the word
    becomes what is inside the braces, instead of the URL cut at its `?`
    (`/search/` -- a search page for a search nobody made).  Plain `{}` is
    unchanged.  The fallback cannot contain `|`: that is app-users.conf's
    field separator.  `_write_launcher` now fills a plain template with
    .replace() rather than %-formatting bash full of `%02X` and `${w%%...}`.
  * app-users.conf: `--app-id <name>` spelled out on every browser line
    except the four generic ones (browser-mini, browser-big, google,
    duckduckgo), which keep the automatic one.  Shared directory (and
    `--download-dir ~/Shared`) on the accounts that want it; **not** on
    dokus, reddit and youtube -- what they download stays in the account.
    Default pages for google, duckduckgo, github, codeberg, reddit, youtube.
    Icons: ARD and arte from Wikimedia, nrwgpt as the OpenAI mark in sky
    blue (`https://cdn.simpleicons.org/openai/38BDF8`).

Tested: launchers generated and run with su replaced by a printer (default
page with no arguments, search with `&` and an umlaut, `{}` passthrough, `~/`
expansion); the conf through the step with a stubbed packagemanager (every
line parses, the four accounts aggregate as expected); the dir=no cleanup
against an empty, a dangling and a non-empty link; purge dry and real against
a built fake state -- two accounts (one a stray), dead links, the marker
files, the su line, the group -- verified afterwards by hand.  NOT tested: a
real su, and the icon downloads (this machine cannot reach the CDN).

## 1.14.292 -- application accounts: several launchers, {} arguments, icons, delete

From the user's app-users.conf (already written as `user | name | app ...`,
which the step could not read -- hence `~/bin/browser-mini` still running
u_browser, an account never created):

  * app-users.conf: `account | name | app | share | dir | desktop | launcher |
    groups | icon`, one line per LAUNCHER.  Accounts are aggregated: the
    strongest share, any dir, all groups; created/set up once.  Then
    `packagemanager user launcher <account> <name> --app ... [--icon]` per
    line.  The old 7-column format (header `name`) still reads.
  * Launcher (packagemanager `_write_launcher`): the argv is built in the
    script -- a word `{}` = the arguments; `{}` inside a word = URL-encoded
    search term, or with no arguments the word cut before its `?`; no `{}` =
    nothing passed (claude's "a second address:" came from an extra ''
    argument).  `~/` in the app = the ACCOUNT's home.  browser-mini/big get
    `--app-id <name>` when missing.  `exec su - u -c 'exec "$0" "$@"' -- argv`.
  * Menu entry: named after the launcher; Exec %U only with {}; Icon from
    `_fetch_icon`: URL, simpleicons slug, empty -> the name, - -> none; fetched
    once into ~/.local/share/icons/lfs-apps (.from records the URL).
  * `user delete <account> [--run] [--keep-home] [--no-archive]`: application
    accounts only (prefix, home under appuser_home or the package tree),
    refused while it runs anything; home archived to /root/<u>-home-<date>
    .tar.gz (0600) first; removes its launchers/menu entries/icons (only ones
    that run as it), ~/Shared links into its home, its su_u_user line,
    account, group, home.  `user remove-launcher <name> [--run]` for one
    launcher.  Both remind that the conf line must go too.
  * The shipped app-users.conf is the user's list, corrected: google/ddg/
    youtube/reddit/github/codeberg search URLs, chatgpt/gemini pointed at
    their own sites (both were claude.ai), codeberg .org, download dirs
    ~/Shared (were /usr/src/u_*), media accounts full, broken ard/zdf/mpv
    lines completed, icon slugs where the name differs (openai,
    googlegemini).

Tested: generated launchers run with su replaced by a printer (search term
with umlaut and &, no args, fixed URL with an extra arg, ~/ expansion), the
conf parser against the shipped file with a stub packagemanager, delete dry
and real (archive, launchers, link, pam regex), remove-launcher leaving a
hand-made file.  NOT tested: real su, icon downloads.

On the machine: u_browser-mini and u_browser-big stay until deleted.

## lfs-backup 1.3.0 -- merge

`merge <archive> [--plan f] [--only/--skip]`: the archive's existing .new
files one at a time, `diff -u` (MERGE_LINES, default 60), then k (keep live,
remove .new), n (take the backup's CONTENT; live owner/mode stay; .new
removed), e (MERGE_TOOL or vimdiff live .new, else $EDITOR .new; asks again),
s, q.  passwd/group/shadow/gshadow refuse n.  Answers from /dev/tty, or stdin
without one.  Tested with piped answers (k, n twice with a 600 live file,
refusal for passwd); suite block extended.

## lfs-backup 1.2.2 -- plan lines keyed by kind; absolute targets

The user's first plan: `~/.bashrc` etc. exist in [user] and [root]; the plan
named them identically and restore took the FIRST matching line, so root's
file followed the user's line.  And `~/` targets read as /root to someone
checking as root (953 "same" ALE files were the main user's, correctly).
Section column is now `kind:section`, the lookup key is kind:name, and the
target column is the resolved path (~/ still accepted).  Older plans are
refused with "write a new one".  Tested: user line skipped, root line kept.

## lfs-backup 1.2.1 -- secrets restored 0600-or-less

Second real backup: excludes worked (1043 files, 9.3 MB; no .git, test,
*~, .netrwhist).  The host modes are unchanged (gshadow 644, Wi-Fi keys
644/664), so restore now drops group/other bits for shadow, gshadow,
wpa_supplicant/*, ssh host keys, ~/.ssh/id_*, authorized_keys, and says so.
Tested with a 664 key and a 644 gshadow -> 600 each.

## lfs-backup 1.2.0 -- restore plan, excludes, ownership by kind

  * `plan <archive> [file]` writes `action | state | section | name | target`
    per file (identical -> skip); `restore/clean --plan file` follow it: skip
    lines are left alone, the target column may be ~/... (home of that kind)
    or absolute.  Unknown actions / short lines stop with the line numbers.
  * `!pattern` lines exclude matching names everywhere (bash [[ == ]], so *
    crosses /).  Shipped: plugin .git and test trees, *~, .netrwhist.
  * Owner on restore by KIND: [root] root:root always; [user] the main user
    (group kept only if it is another existing group); [system] recorded
    names that exist, never the main user, else root.

From the user's first real backup (manifest reviewed): root's .bashrc and
.bash_profile were links into ~/LFS/lfs-config and recorded as n76310's --
by name that restores a root dotfile the main user can edit.  Also on the
HOST, not the tool: /etc/passwd, /etc/group, /etc/hosts owned by uid 9999
mode 664/774; /etc/gshadow 644 (world-readable hashes); most
wpa_supplicant PSK files 644/664; /etc/vimrc owned by n76310 664.
/usr/share/vim/vimfiles held only cmake's files -- dropped from the config.

Tested: plan with a skip and a moved target, root file ownership, clean by
plan, a malformed plan line; suite block extended.

## lfs-backup 1.1.0 -- named sections, --only/--skip, clean

  * `[user:vim]`, `[system:accounts]` ...: a section's NAME (default: its
    kind) is recorded per file in the manifest (7th column; older archives
    fall back to the kind).  `--only a,b` / `--skip a,b` select by name or
    kind for create, restore and clean.  `sections [archive]` lists them.
  * `clean <archive> [--run]`: removes <target>.new for the archive's files
    only when its content is still what restore wrote; an edited .new is
    kept and listed; .new files from anything else are never touched.
  * The shipped backup.conf is the user's list, sectioned, plus vim
    (~/.vimrc, ~/.vim for user and root; /etc/vimrc, /usr/share/vim/vimfiles)
    and /etc/pkgusr/backup.conf itself.  /etc/rc.d is NOT taken whole: its
    init.d scripts and rc?.d links come from the bootscript packages.

Tested in the sandbox (sections from config and archive, --skip, --only,
clean with one edited .new); suite block extended.

## 1.14.291 -- lfs-backup replaces lfs-config

lfs-config was a git-repo manager (init/pull/push/adopt/mirror/undo).  The
user wanted a backup: one list of files, carried to a new system, put back
without replacing anything.

  * /etc/pkgusr/backup.conf: [user] (~ = PKGUSR_SYS_MAIN_USER's home, read
    from the environment or /etc/profile.d/pkgusr-system.sh), [root],
    [system]; globs; a directory takes its files.  Ships the user's list plus
    suggestions (passwd/group/gshadow with shadow, hostname, hosts, resolv,
    inittab, clock, console, profile, inputrc, sysctl, modprobe.d, sshd +
    host keys, app-users.conf, packagemanager.conf, ~/.gitconfig, ~/.ssh/config).
  * `create [--run] [archive]` (root): tar.gz with a manifest of mode + owner
    and group NAMES (ids resolved through the tree's own passwd/group); a
    symlink is stored as its target file.  Archive 0600 (secrets).
  * `restore <archive> [--run]` (root): missing -> created with mode/owner
    (old main user's name -> this system's main user; unknown names -> root,
    reported); identical -> left, mode differences reported; different ->
    <file>.new; passwd/group/shadow/gshadow ALWAYS .new.  Missing parent dirs
    under a home belong to that user.  The .new list is printed at the end;
    an identical existing .new is not rewritten.
  * LFS_BACKUP_ROOT restores into (or backs up from) a mounted tree.
  * Makefile installs lfs-backup + backup.conf (yours kept, .new beside),
    removes a retired /usr/bin/lfs-config.

Tested end to end in the sandbox (list, create, show, restore dry and real,
re-run); suite block replaced with a functional one.

## 1.14.290 -- machine.conf [gstreamer10] gst_debug = true

The user wants GST_DEBUG logging.  The book configures the core with
`-D gst_debug=false`; the machine option REPLACES that switch (tested:
apply_machine_opts turns the script's `-D gst_debug=false` into
`-Dgst_debug=true`).  `gstreamer:gst_debug` is the subproject form -- not
applicable to BLFS's separate core package, not added.  Plugin packages must
be rebuilt after the core: gstconfig.h's GST_DISABLE_GST_DEBUG is compiled
into each of them.  No tool changed; the version moves with the stack file.

## 1.14.289 -- launchers: a stale account, and an empty argument

    ~ > browser-mini
    No passwd entry for user 'u_browser'

~/bin/browser-mini was written when the account was still u_browser; every
later setup said "already exists -- left alone".  Launchers and menu entries
that carry this tool's header ("# Runs ... as the application user ..." /
"Comment=Runs as the application user ...") are now rewritten when they
differ from what would be written; files without it are left alone.

The CURRENT writer was also wrong: `su - u -c "app $(printf '%q ' "$@")"`,
and printf '%q ' with no arguments prints '' -- every launch without a URL
passed one empty argument.  Now `exec su - u -c 'app "$@"' -- <name> "$@"`:
shadow su passes what follows the user name to the shell (checked in
su.c 4.20.2), so bash gets $0=<name> and exactly the typed arguments (n=0
with none).  Tested the writer (stale rewritten, current kept, hand-made
kept) and the argument count.

Pre-existing in the upload: "a launcher could point at a program that does
not exist" (its sed range no longer matches the call).

## 1.14.288 -- `script install mesa` ran the OLD version's script

    $ build p_mesa --script /usr/src/pkgusr/p_mesa/install_Mesa-25.3.5 --phase install --force
    (Mesa 26.1.7 is what is installed)

`_versioned_script_in` returned the alphabetically first install_<name>-<ver>
in the home, and every version's script stays there.  It now takes the one
install_last names, else the newest by mtime.  Tested both paths; suite runs
it on a fake home.

Also: `# user 'p_<pkg>' already exists` is no longer printed on every build
(the build calls add-user with _QUIET_EXISTING=1); `lfs-helper add-user`
still says it.

## 1.14.287 -- three undefined names (pyflakes)

    could not work out what WebKitGTK-2.52.5 depends on -- NameError: name 'ignore' is not defined

  * cmd_install's one-package missing-dependency check used `ignore`, a
    local of build_install_plan.  Every non-recursive install printed the
    NameError instead of its missing dependencies.  It now builds the same
    set from args.ignore.
  * cmd_script_status: `versions.get(...)` in a block that cannot currently
    run (its states are script states); now `assess(u, None, run_cmd=False)`.
  * lfs `_accounts_root`: `read_config()` does not exist; the NameError was
    swallowed, so a configured pkgusr_subdir/cfguser_subdir was ignored.
    Now load_config().

pyflakes finds nothing else but STACK_DIR (globals()-guarded on purpose).
Suite: runs pyflakes on packagemanager, lfs, blfs when it is installed.

## 1.14.286 -- the session group: <prefix>_xdg-runtime

    /tmp/xdg-n76310 is group 'n76310', which is not a shared group -- u_x was not added
      Set up a runtime group for the session first, then re-run this.

Nothing ever set one up.  The user's decision: one named group,
nimgnu_xdg-runtime, on the main user's XDG runtime directory; every shared
u_* account and the main user in it.

  * packagemanager `xdg_runtime_group()` = collector prefix + "xdg-runtime";
    `_join_xdg_runtime_group` creates it (collector range), adds main + u,
    and chgrp/chmod 0750 the runtime directory if it exists now.  The old
    "read the group off the directory" rule and its tests are replaced.
  * The directory is recreated each boot, so the SESSION applies the group:
    app-users writes /usr/bin/xdg-runtime-share (dir 0750 + g+rw on
    wayland-N and pipewire-0 sockets, polling ~30 s as they appear) and
    /etc/profile.d/xdg-runtime-share.sh (dir only, at login).  Not the
    session bus: dbus refuses other uids.  The user's sway config is not
    edited; the step prints the `exec xdg-runtime-share` line to add.
  * app-users expect= requires the helper, so the cached step re-runs.

Tested: the generated helper, run as a non-root member, grouped the dir
(0750) and the wayland socket (g+rw), left the .lock alone.  Not tested in a
real session: whether pipewire lets another uid in beyond the socket mode.

## 1.14.285 -- "done" is not "current", and media's entries were done by sway

    media  1/19 done        (with 189 of 215 packages installed)
    ... ~70 lines of "(book is newer)" in `stack media --status --full`

By design a stack run builds what is MISSING and never updates what is
installed; `update --stack <name>` does that.  Two displays hid it:
  * done counts read only the stack's OWN cache.  sway includes media, so
    media's entries were recorded under sway.  The list and --status now
    count an entry done if ANY stack's cache has it.
  * --status printed the per-package "(book is newer)" only with --full.  It
    now prints `behind : N installed older than the book (...)` and the
    `update --stack` command.  The list shows "N entries behind the book"
    (top-level entries only -- the dependency tree is --status's job).
Tested: the list with stubbed book/user data.  Status blocks' failures are
pre-existing in the uploaded zip.

Noticed in that status (unverified): spirv-llvm-translator and libclc show
installed at 22.x, but both last ended in failures under the record bug --
check `llvm-spirv --version`.  libical 3.0.20 -> 4.0.5 is a major (soname)
bump: update it with -R.

## 1.14.284 -- `packagemanager stack` lists the stacks

`name` is optional now.  Without it: every *.stack in /etc/pkgusr/stacks
(and stacks/ beside the tool if different), its description (the header's
text after " -- "), buildable entries done/total from the stack cache (the
included avoid list is not counted), and a `.new waiting` note.  avoid.stack
shows as "never built".  Suite: the sway line is listed.  README shows it.

## 1.14.283 -- app-users' probe judged accounts it does not manage

The 1.14.282 probe failed after a correct run: it checked EVERY u_* account,
and u_test (made by hand, not in app-users.conf) is still /home/u_test.  A
permanently failing probe also re-runs the cached step on every stack run.
It now checks only the names in app-users.conf.  Tested with a stub getent:
a managed account in /home fails, an unmanaged one does not.

The failure text for a cfg entry said "MISSING A FEATURE ... optional
dependency" and suggested installing one.  A cfg entry now gets: the step ran,
what it keeps true is still false, read its output, run it again.

## 1.14.282 -- application homes in one subdirectory, as configured

    # ls /home
    n76310  tester  u_browser-big  u_browser-mini  u_claude  u_test

The machine's layout is appuser_home=/home/shared_user (history, "the user's
system").  `_relocate_app_home` ignored it and moved every account to a
hard-coded /home/<user>; `_setup_application_user` chmod-ed
appuser_home()/<user> instead of the real home; `lfs` defaulted
appuser_home to /usr/src.

  * APPUSER_HOME_DEFAULT = /home/shared_user (packagemanager), the same in
    lfs's layout defaults; `appuser_home` in the config still overrides.
  * Relocation targets appuser_home()/<user>, from the package tree OR the
    old /home/<user>; creates the subdirectory root:root 755; re-points the
    main user's ~/Shared/<Name> links into the new home.
  * `user setup` relocates too, so `cfg app-users` moves existing accounts;
    its expect= fails while any u_* home sits directly in /home, so the
    cached entry re-runs.

Tested in the sandbox: home moved with contents, 0750, parent created, link
re-pointed.  Tests pinning the old /home and /usr/src defaults updated.

## 1.14.281 -- no version record was written on a normal install

    .pkgusr-installed: LLVM-21.1.8    install_last: LLVM-22.1.8    llvm-config: 22.1.8

The "why is LLVM in the plan again" answer.  cmd_build's success has two
branches: `--phase all|update` (every packagemanager install) and a
single-phase run finishing the last phase.  .pkgusr-installed was written
ONLY in the second.  VERSION, written before both, parsed only
name_version="..." -- the generator writes '...' -- so it was never written
for BLFS scripts either.  Readers fell back to install_last, staged before
the build (the webkitgtk/LLVM "failed build advanced the version" bug).
1.14.273's seeding then pinned the OLD version with nothing to update it.

`_record_installed` writes both records, parsing either quote style, and
both success branches call it.  Suite: both calls, and a functional run of
the function; fails on 1.14.280.

On the machine: markers seeded since 1.14.273 are stale for every package
that installed successfully since -- listed by a one-off in chat, set by hand
(LLVM: 22.1.8).

The manifest cleanup found the pollution in 11 manifests and 4 pkg.lst
files, not only LLVM's (gst10-plugins-bad, libclc, libnftnl, librice,
libsndfile, mesa, opencv, pkgusr, shadow, webkitgtk).

## 1.14.280 -- the earlier-stages claim took root's files from LLVM's manifest

    # claiming files from earlier stages of p_llvm ...
    # gave 'p_llvm' 13 path(s) from its earlier build stages

1.14.278 stopped the lease lending LLVM's polluted root entries, but the
claim step (before every phase) CHOWNS root-owned manifest entries to the
package for good: su_u_user and the tools became p_llvm's.  The claim exists
for chapter 7's root-built leftovers under the same step name.

Now: once the package has installed as itself (.pkgusr-installed or VERSION
in its home), only its -tmp/-pass1/-pass2/libstdcpp stage manifests are
claimed from, never its own.  Claim blocks 87/197/210/214 pass.

On the machine: chown the 13 back to root and run the 1.14.278 manifest
cleanup.  Why LLVM is in the plan as "update" again is NOT known yet --
its record should say 22.1.8 after the run that reached libclc; asked for
.pkgusr-installed and install_last.  The install phase re-runs cmake+ninja
(the compile is in install_pkg) but the build tree is kept, so ninja should
have little to do.

Pre-existing (upload): block "a failed build makes no install claim" fails
on libdisplay-info and poppler after sway.stack's git marker.

## 1.14.279 -- firmware: patterns at any depth, flat names from WHENCE

    !! FIRMWARE_ONLY asks for 'iwlwifi-*.ucode', which is not in .../linux-firmware
       intel/iwlwifi/iwlwifi-100-5.ucode ...
    !! this config builds firmware INTO the kernel, so the build cannot proceed

linux-firmware moved the iwlwifi blobs into intel/iwlwifi/ and keeps the flat
names drivers ask for as `Link:` lines in WHENCE (its copy-firmware.sh makes
the links).  The sparse checkout already fetched the files at their new depth
(no-cone patterns match anywhere); the install looked at the top level only.

  * A pattern entry now matches files at any depth (and counts WHENCE link
    names); files keep their paths (cp --parents).
  * After a selective install, every WHENCE `Link:` whose target was
    installed is created, never over a real file.  `intel` alone now yields
    the flat iwlwifi names too.
  * No-cone sparse checkouts include /WHENCE.

Tested on a fake checkout: both blobs copied under intel/iwlwifi/, three
links made, a link to a missing target skipped.  WHENCE's exact format is
from memory (gitlab unreachable).

**Also fixed:** 1.14.270 broke two existing suite checks -- the mesa probe
must use `test -e a -o -e b`, and the llvmpipe comment must sit directly
above `book mesa`.  libglvnd now comes before that comment.

**Pre-existing suite failures** (present in the uploaded zip, not touched):
alsa option for gst-plugins, mesa software gallium/vulkan drivers in
machine.conf, webkitgtk USE_LIBRICE / USE_WOFF2 / woff2 probe, openh264
out-of-book markings.

## 1.14.278 -- LLVM's manifest swallowed root's files, and the lease lent them

    #   leased /etc/pam.d/su_u_user (755 root:root) to p_llvm for this phase
    #   leased /usr/bin/lfs (755 root:root) to p_llvm for this phase  ... 14 files

LLVM's compile is generated into install_pkg (OPEN, 1.14.273), so its
install window lasted hours.  Root ran `make install` of these tools and
`cfg app-users` inside it; the touched-file scan is by time window and keeps
root-owned files, so they entered LLVM's manifest.  The lease then treated
each as LLVM's own root file and chowned su_u_user -- run by root on every
su -- to p_llvm, every install round.

  * **Scan:** when a phase ran as the package user (not as_root, not
    chown-after), a root-owned file it "touched" is not recorded -- it cannot
    have written one; a leased file it rewrote is its own after settle.
  * **Lease:** a root-owned file is lent only if it is setid (bit or
    setid.conf) or the package's configure commands write it.  A manifest
    claim alone is no longer enough.  Suite block 111 case 7; fails on
    1.14.277.
  * Existing polluted manifests: one-off cleanup in chat (tool files,
    su_u_user, S99power-perms, completions).

**libclc: "Producer LLVM22.1.8, Reader LLVM 21.1.8"** -- llvm-spirv is still
the 21 build.  spirv-llvm-translator failed at 22.1.5 before the 1.14.273
marker fix, so its record says 22.1.5 and the plan skipped it (same poisoning
as LLVM's).  Fix on the machine: rebuild it explicitly, then libclc, mesa.
After an LLVM major bump, `packagemanager update llvm -R` rebuilds dependents.

## 1.14.277 -- kernel.conf CONFIG_SET

lfs-kernel had no way to say "this machine always wants option X": the config
came from the running kernel, a refresh answered new symbols, and anything
else meant menuconfig by hand every time.  `CONFIG_SET="SYM=val ..."` (y, m,
n, number, string) is applied after the refresh with scripts/config, resolved
with olddefconfig, and READ BACK -- a value the kernel reverts (missing
dependency, unknown symbol) is named and stops before compiling.

Shipped value: `LEGACY_TIOCSTI=n` (shadow 4.20 su detaches root's `su -`
shells while TIOCSTI is allowed).  An edited kernel.conf is kept by
`make install` (.new beside it), so an existing machine adds the line by hand.

Tested: the apply/read-back block on a fake tree (disable taken; an unknown
symbol reported, exit 1).  Kernel blocks 155 and 401 pass.  Not built.

## 1.14.276 -- lfs-helper regroup-dir

    /etc/pam.d  p_bash-completion:nimgnu_bash-completion  drwxrwxr-x

A directory shared through the wrong group.  `lfs-helper regroup-dir <dir>`:
  * installers = packages whose manifest or pkg.lst has a direct child of it,
    package/config accounts owning an entry in it, and its owner;
  * asks the new name (1 dir-named, 2 owner-named, typed, q) -- pam.d gives
    nimgnu_pam-d;
  * members of the old group keep it only if they own, or install into,
    another directory of that group -- found on EVERY real filesystem
    (a missed mount would have dropped memberships);
  * prints the plan, applies only on y; updates collector-map and granted.
  * Leaves the old group in place and says when it is on no directory.

Tested in the sandbox: installers found, two members dropped, the owner and a
member of another directory kept, q cancels, new group at 90000.

(The 1.14.275 open item on /etc/pam.d stays: it should be root's.  This
command at least narrows who can write it.)

## 1.14.275 -- su to application users: four faults, one symptom

    ~ > su - u_browser-mini
    su: Authentication failure
    su: Authentication token manipulation error

  1. **/etc/pam.d/su had no pam_exec line.**  Shadow's configure rewrote su
     (1.14.263); `cfg app-users` was `done (stack cache)` and never re-ran.
     **A cached cfg entry with expect= is now re-checked on every run** and
     re-run when the check fails.  shadow-pam and app-users got expect=
     probes (su setuid root + pam.d files; su calls su_u_user, root owns it,
     caller check present).  Probe tested against good and bad files.
  2. **SECURITY: su_u_user compared the TARGET with a list containing it**
     (`[[ "$USERS" =~ "$PAM_USER" ]]`, empty PAM_RUSER filled with PAM_USER)
     -- always true: any account could su to every listed account without a
     password once the pam line was there.  Now `[[ -n $PAM_RUSER ]] || exit
     1` and a whole-word check on PAM_RUSER.  Existing files are repaired in
     place with a backup.  Tested: main user passes, another u_ and an empty
     caller are refused.
  3. **SECURITY: su_u_user was owned by p_librice** (attributed to librice's
     build window) -- a package user could replace a script root runs on
     every su.  app-users forces root:root 755 on every run.
  4. **"token manipulation error"** = the account step demanding a new
     password: /etc/shadow last-change 0.  app-users locks an EMPTY password
     field (Enter would have logged in) and sets last-change when it is 0.
     Tested on a sandbox account.

**Open:** /etc/pam.d itself is p_bash-completion:nimgnu_bash-completion 775
-- every member (bash-completion, gstreamer10, linux-pam, shadow) can replace
any PAM file.  It should be root-owned; collector grants on /etc/pam.d need a
rule.

## 1.14.274 -- the slow scan, and CMake's wrapped permission error

**"scanning the tree ... takes a moment" took minutes** after a two-second
install.  Every phase end walked the whole tree five times (snapshot,
snapshot_dirs twice, two `find -newer`), and every walk used
`-not -path "$SRCROOT/*"` -- which filters AFTER descending, so each one
went through /usr/src: every package's unpacked sources and build trees.
Now `-prune` (same output: compared old vs new on a synthetic tree, both
snapshot lists and both touched lists identical), snapshot_dirs once, and one
walk for touched files+dirs.  Scan-related suite blocks pass; block 240's
string check accepts the pruned form.

**nvtop stopped after one round** on a plain permission error.  CMake wraps
it: `...metainfo.xml": Permission` / `denied.` -- no line matched, round 2
found nothing and the loop ended.  `unwritable_dirs_from_log` joins each
`file INSTALL` block; the repair gate also accepts "file INSTALL cannot".
Tested on nvtop's log text.

The retry loop itself already runs while each round fixes something (cap
20, stops when the same directories repeat) -- it was the parser.

## 1.14.273 -- a failed LLVM update was taken as installed

    CMake Error ... Could not find a configuration file for package "LLVM"
    compatible with requested version "22.1.0" ... version: 21.1.8

The mesa plan was 9 entries (LLVM failed on its patch, 1.14.272); the
re-run's was 6, without LLVM.  `User.version` reads `.pkgusr-installed`
(written after success) and, for a package built before that marker
existed, falls back to `install_last` -- which lfs-helper replaces BEFORE
the build.  So LLVM's failed 22.1.8 attempt made it "current".

The staging step now seeds `.pkgusr-installed` from the OLD install_last
before replacing it (only when the marker is absent).  A failure then leaves
the old version recorded.  Tested: the version extraction.  Suite: grep.

On the machine the record is already wrong -- one-time fix:
    echo LLVM-21.1.8 > /usr/src/pkgusr/p_llvm/.pkgusr-installed

### OPEN -- LLVM's compile is generated into install_pkg

The page creates /etc/clang/*.cfg as root BEFORE cmake (on purpose: SSP for
compiler-rt), and the phase split starts install at the first root block,
so cmake + ninja + `ninja install` all land in install_pkg.  It works, but
"re-run only the install step (no recompile)" is false for LLVM, and a
repair round in install recompiles.  Needs a rule for a root block the page
says must precede the build.

## 1.14.272 -- extra downloads were saved under the tarball's name

    HTTP request sent, awaiting response... 416 Requested Range Not Satisfiable
        The file is already fully retrieved; nothing to do.
    patch: **** Can't open patch file ../llvm-22.1.8-upstream_fix-1.patch

`_pp_unpack` called `_pp_fetch "$li"` for each additional_links entry with no
output name, and `_pp_fetch` defaults the name to `$pkg` (the openh264
rename).  So every patch was `wget -c -O <the tarball>`: 416 when the tarball
is bigger (patch silently missing), and appended onto it when smaller.  Now
`_pp_fetch "$li" "$f"`, and a missing file after the fetch is an error.

Every BLFS page with a patch or extra tarball was affected since that rename.
Tested with a stub wget.  Suite: grep in "one list, two entry points".

The run was mesa's dependency plan updating LLVM to the 13.1 book's 22.1.8
-- hours; there is no skip-dependencies switch.

## 1.14.271 -- libglvnd taking Mesa's headers was called a bundled copy

    /usr/include/GLES/egl.h belongs to p_mesa -- handing it to p_libglvnd
    ! libglvnd has now taken three files, one per round, from 'p_mesa'.
    ! It is building a BUNDLED COPY of that package ...

It was not.  Mesa with glvnd=disabled owned GL/GLES/EGL/KHR headers and
libGL; libglvnd legitimately replaces them.  meson stops at the first file
it may not chmod, so the log named one per round, and the 1.14.116 streak
rule (3 single handovers from one owner) fired.

`meson_takeover_from_log` now, after a handover, reads
`meson-info/intro-installed.json` (found by walking up from the source path,
no further than the package user's home) and hands over EVERY planned
destination still owned by that same package -- one round.  Not done for a
subprojects/ source, and only a subprojects/ source now counts toward the
bundled-copy streak, so libdisplay-info's case still stops.

Tested in the sandbox with two users: 1 logged + 3 planned files moved, a
file outside the plan untouched; a subproject source still sets the streak.
Suite: grep checks; "the directory was never the problem" and "one file per
round" blocks still pass.

**Open:** directories (GL/, EGL/, KHR/) owned by p_mesa still get one
collector-group question each.

## 1.14.270 -- Mesa with glvnd; libglvnd in sway.stack

The user asked for it.  `[mesa] glvnd = enabled` in machine.conf, and a
`git libglvnd` entry directly before `book mesa` in sway.stack.

  * **libglvnd is NOT a BLFS page** (the book only links GLFS).  An earlier
    chat reply said it was -- wrong.  URL is the canonical freedesktop
    gitlab; tag v1.7.0 and option names CHECKED on NVIDIA's GitHub copy.
    Default options.
  * **One go, or GL breaks**: between libglvnd's install and Mesa's
    rebuild, libGL.so.1 is glvnd's with no vendor.
        packagemanager stack sway --only libglvnd,mesa --run
    Existing binaries keep working (same sonames).
  * Mesa's probe now also requires 50_mesa.json and libGLX_mesa.so.0, and
    its `a; b` form (first test ignored) became one expression.
  * **`--clean` never deletes a file another package owns.**  Mesa's old
    manifest lists libGL.so.1, which libglvnd installed before the Mesa
    rebuild -- older than the install start, not rewritten: `_orphan_sweep`
    would have deleted the GL library.  It now skips files not owned by the
    package user.  Tested with a stub remover.

Suite: glvnd-before-mesa order and the sweep guard, in "one list, two entry
points".  Not built.

## 1.14.269 -- mesa-demos: libdecor's demo wants opengl.pc

    subprojects/libdecor-0/demo/meson.build:8:9: ERROR: Dependency "opengl" not found

Not a missing stack entry.  opengl.pc is libglvnd's, and machine.conf has
`glvnd = disabled` for Mesa, so Mesa ships gl.pc/egl.pc/glesv2.pc and no
opengl.pc -- by design.  Only libdecor's DEMO (a meson subproject pulled in
by mesa-demos' wayland demos) asks for it.  diag.stack passes
`-Dlibdecor-0:demo=false`, and wipes `build/` before `meson setup` in both
meson entries, since a failed setup leaves it half-configured.

**The failure box misleads here**: "packagemanager install opengl" -- there
is no such package, and installing libglvnd without rebuilding Mesa against
it would not help.  Not changed; worth a pc-module note later.  (1.14.270
switched the machine to glvnd.)

**machine.conf `[mesa] gbm = enabled`.**  Mesa builds gbm by default on
Linux, and sway works, so it is there.  Named so a Mesa that cannot build
it fails at configure rather than finishing and breaking wlroots.  No
rebuild needed.

`libdecor-0:demo` is from memory (gitlab unreachable) -- if meson says
"Unknown option", the name is in
`subprojects/libdecor-0/meson_options.txt` in the clone.

## 1.14.268 -- diag.stack: GPU diagnostic tools

New optional stack, none of it in the book: mesa-demos (glxinfo, eglinfo),
vulkan-tools (vulkaninfo), libva-utils (vainfo), nvtop.

  * **vulkan-tools and libva-utils pick their tag at build time** from the
    installed version (`pkg-config --modversion vulkan` / `libva`).  Both
    must match what is installed, and a fixed pin breaks on the next book.
    Tag patterns checked with git ls-remote.
  * **nvtop's vendor is the only choice in the file**, in a marked block at
    the top.  Every backend defaults ON on x86, so all are named; ON is
    AMD only (this machine).
  * **mesa-demos is NOT CHECKED**: gitlab.freedesktop.org was unreachable.
    Pinned mesa-demos-9.0.0; option names from memory -- first thing to
    look at if it fails.

Tested: parsed, the four generated scripts pass `bash -n`, libva-utils tag
selection on a real clone.  The conventions and version suite blocks pass.
Not built.

## 1.14.267 -- id ranges, and cfg power's three false failures

**Ranges, one per kind of id.**

    package users + private groups   10000-20000
    collector groups (no account)    90000-98999
    application users (u_*)          30000-39999

Found on the machine: `nimgnu_python-modules`, `-xorg7-input-driver`,
`-perl-modules` were group AND login account at 10096/10147/10162, home
`/usr/src/pkgusr/p_nimgnu_...` -- `sysgroup create` ran the package-user
helper.  It now calls `_create_collector_group`, group only.  `u_*` were
at 10324-10349 among the package users; `user create` now uses
`APP_UID_MIN/MAX`.  `nimgnu_power` was 997 (power.sh: system groupadd);
it now asks `packagemanager sysgroup create`.

The machine's existing ids are repaired by a one-off script given in chat
(dry run by default): removes the collector accounts, renumbers collector
groups into 90000+, u_* into 30000+, re-owns files on every real and tmpfs
mount, and puts each file's mode back -- chown/chgrp clear setuid, which
is how 1.14.265 lost su.  Tested in the sandbox on fake accounts: setuid
bit, group members and home ownership kept.

**power.sh, three false `!!`:**
  * poweroff/reboot are symlinks to halt; `stat` read the link (777).  It
    now resolves each path and handles every target once.
  * it linked only into rcsysinit.d; LFS's sysinit runlevel is rcS.d.
  * the two udev lines that never matched (KERNEL=="state", =="bootlog")
    are now removed, not explained -- the user asked.  No bootlog account
    or group is needed.

Suite: greps in "one list, two entry points"; the 1.14.266 files fail all
five.  Tested: power.sh's udev cleanup on sample rules.

## 1.14.266 -- cfg power could not find the collector prefix

    !! no collector_prefix in /etc/pkgusr/packagemanager.conf

power.sh parsed packagemanager.conf with the lfs config's JSON pattern
(`"collector_prefix": "..."`); that file is `key=value`.  It could never
match, and on a booted system with no lfs config it stopped the stack.  Two
parsers, one fact, again.

packagemanager now exports the RESOLVED `LFS_COLLECTOR_PREFIX` and
`LFS_MAIN_USER` to every cfg script: environment, lfs config,
packagemanager.conf, then the collector groups on the system -- never a
built-in default.  power.sh reads the variable, and falls back to the
conf's real `collector_prefix=` line.

Suite: grep checks in "one list, two entry points"; the old power.sh fails
them.  Tested: power.sh's group step with and without the variable.

**The stack cache hides the repair.**  `stack services --run` printed
`cfg shadow-pam  done (stack cache)` and did not run it, so the stripped
setid bits stayed stripped.  `--only shadow-pam --run` runs it.  Whether a
cfg entry should ever be cached is open.

## 1.14.265 -- the earlier-stages claim stripped every setuid bit

    ~ > su -
    su: Authentication service cannot retrieve authentication info

On the booted machine su had no u+s, nor had the rest.  The cause is in
the configure output of 1.14.263's run:

    # gave 'p_shadow' 16 path(s) from its earlier build stages

`_claim_earlier_stages` runs before EVERY phase and chowns root-owned
manifest entries to the package user -- its own manifest included, not only
-tmp/-pass stages.  chown clears setuid, so su, passwd, chage ... went
4711 root -> 755 p_shadow.  The lease then saw files the installer already
owned and had nothing to restore.  The claim fired before the lease could.

`_claim_candidates` now skips any file with a setuid or setgid bit; those
are the lease's (copy aside, restore on failure, setid.conf on success).
Suite block 111 case 6; checked to FAIL against 1.14.264.

**On the machine:** the bits are already gone, and shadow-pam's step 3
applies setid.conf -- that is the stack's own repair.  It needs root, and
su is what broke: log in as root on a tty, or run it from the chroot.

**`update --clean` does not touch this.**  It is opt-in, removes only
old-manifest files the new install did not rewrite, and never under /etc,
/var, /boot, /home, /root, /srv.

## 1.14.264 -- a package reclaims its own files

The rule, from the user: **a package owns what it installs, whoever holds
the file now.**  The lease already settled a rewritten file to its
installer, but on INSTALL it only leased the manifest's ROOT-owned entries.
A manifest file another package had taken was not leased, so a bash
redirect or `cp` over it failed with a wording no repair parses -- the same
shape as shadow's /etc/pam.d/su.

`_lease_candidates` now takes every manifest entry not owned by the
installer.  The guards stay in `lease_files`: package accounts only, root
only when the manifest claims it, no symlinked directory.  On success a
rewritten file stays with the installer; an unchanged one goes back.

Suite block 111, case 5; checked to FAIL against the 1.14.263 lfs-helper.
Not run on the machine.

## 1.14.263 -- the lease: hand files over before a phase, not after it fails

    /usr/src/pkgusr/p_shadow/install_Shadow-4.20.2: line 153: /etc/pam.d/su: Permission denied

/etc/pam.d/su was p_linux-pam's, 644.  The repair loop recognised nothing
in a bash redirect's wording, granted /etc/pam.d (never the problem) and
stopped.  Every tool words that refusal differently, and each needed its own
parser -- and the setid pass (root takes the file) and the 1.14.261
take-back (a repair hands it back) were two halves of one cycle.

**The lease**, in `run_phase_as` -- the one runner -- around every
install/configure/all/update phase, as root:

  * **before:** each file the phase will write that another account owns
    is COPIED to `$STATE/leases/<pkg>/` with owner and mode, and chowned
    to the installer.  Copied, never moved: the phase starts with
    `su - p_<pkg>`, and su, its pam file and unix_chkpwd must exist.
  * **failure** (including exit 0 with a failure in the log -- it settles
    AFTER that check): every copy back, owner and mode, read back.
  * **success:** a setid.conf path gets its policy; an unchanged file goes
    back to its owner; a rewritten one belongs to the installer.
  * a ledger left by a killed run is restored before the next lease.

**Which files:** the manifest's ROOT-owned entries (install), and what
`configure_pkg` writes (configure) -- `lfs-helper script-targets`: redirects,
tee, install/cp/mv/ln destinations, sed -i, for-loops expanded, heredoc
bodies and comments skipped, /tmp /dev /proc /sys /run ignored.

**Security:** a root-owned file is leased only when this package's manifest
claims it (the script is the package user's to edit; one line could name
/etc/shadow).  Non-package accounts' files never.  No path through a
symlinked directory.  The first install over another package's file cannot
be predicted, so the repair loop remains the fallback -- minus its root
take-back, which is gone.

**One setid table.**  `_setid_known` had its own list saying 4755 while
setid.conf said 4711, so `cfg shadow-pam` and `setid --run` corrected each
other.  It reads setid.conf now (the dbus helper line moved there), and a
requested bit on a path setid.conf names is left to setid.conf.

**The stale script on the machine.**  `packagemanager stack services` run
from ~/lfs read ~/lfs/services.stack, and `cfg` entries run
`<that dir>/<name>.sh` -- an old shadow-pam.sh.  packagemanager now warns
when a stack or cfg script found there differs from /etc/pkgusr/stacks.

shadow-pam asks `lfs-helper script-targets` for its pam.d set (one parser).
Stack stamps: all at 1.14.263 -- 1.14.262 bumped the tools and not the
stacks, which the suite reports.

**Tested:** `run-script` end to end with real su, two throwaway package
accounts and sticky directories (failed configure restored; install over a
root 4711 file settled to 4711 root:<pkg>; successful configure owned by
the installer; interrupted lease restored).  Suite block 111 does the same
without su; it FAILED until the fixture left /tmp (script-targets ignores
/tmp) and `_setid_conf` survived `set -u`; checked to FAIL against the
1.14.262 lfs-helper.  Whole suite, all 429 blocks, run against both trees:
identical FAIL lines except the stack-version ones 1.14.263 fixes -- the
1.14.262 zip shipped stacks still stamped 1.14.261.

**Not tested:** a real package build on the machine.

### Suite: pre-existing, not from this release

  * Block "one quote character, three symptoms" deletes the suite's
    counter directory; every PASS/FAIL total after it reads empty.  Same
    on the 1.14.262 tree.
  * `--only` of a block that uses `_hlv` without block 114 ("the version
    is what FINISHED") died on `_hlv: unbound variable`.  Fixed for block
    121 ("one list, two entry points"), which now sets it itself; other
    blocks may share the shape (grep `_hlv` before relying on --only).

## 1.14.262 -- shadow's pam.d files, and the cache that hid three fixes

    passwd: pam_start() failed, error 26
    login: PAM Failure, aborting

**The cache.**  The first try at this fix did not fire either, which is how
the real bug turned up: blfs's index cache was keyed on the book's size,
mtime and a hand-bumped CACHE_VERSION -- not on the code.  An edited
extractor rendered from the index the OLD code built.  That is the whole
story of 1.14.212 and both poppler patches "not firing".  `_book_stamp` now
includes `_build_id()`, so any edit to blfs re-indexes once (~20s).

**The walk.**  Shadow's commands are in `div.configuration > div.sect3 >
div.sect4 > pre.root`, and `extract_commands` dropped every div that was
not a note.  It now descends into `div.sect4`/`div.sect5` with the same
rules (guards included) and keeps their titles as `##` comments.  The top
level is unchanged byte for byte.

**Proved against a rendered book, not a sample.**  The BLFS source was
cloned and rendered (`make nochunks REV=systemd`).  Before and after, for
all 146 pages with a configuration section: 141 scripts byte-identical, no
build or install phase changed anywhere, and exactly five configure phases
gained blocks -- the five pages the XML says have commands in sub-sections:
Shadow, MIT-Kerberos, NFS-Utils, SANE, Samba.

  * Shadow: login.defs, login, passwd, su, chpasswd+newusers, chage, the
    `for PROGRAM` loop, access and limits renames.  16 pam.d files.
  * NFS-Utils, SANE: the new blocks are all guarded (SKIPPED).
  * Samba: `systemctl enable` lines (the shim's job); smb.conf examples
    have no command markup and stay out.
  * **MIT-Kerberos: see OPEN below.**

**`cfg shadow-pam` checks the SET.**  It read two files and said "in
place" while fourteen were missing.  Now `_book_pam_set` reads each
package's `configure_pkg` (every `/etc/pam.d/<n>` on a live line, plus the
words of a `for VAR in ...` loop writing `/etc/pam.d/${VAR}`) -- linux-pam 5,
shadow 16.  The script comes from `packagemanager script fetch`; if it names
no pam file (the stale pre-1.14.262 one), it is fetched again with
`--regenerate`, so a correct script is never regenerated just for a check.

**The su trap.**  Shadow's su block has no pam_exec line.  app-users greps
for `su_u_user` and re-adds it, and runs after shadow-pam in services.stack;
the suite now asserts that order.  shadow-pam says so when it happens.

Suite: block 110 renders a shadow-shaped page through the generator (with a
fresh BLFS_STORE), and runs `_book_pam_set` on the output.  Checked that it
FAILS five ways against 1.14.261's blfs.

### OPEN -- MIT-Kerberos's configure phase is now a transcript

It gained a KDC walkthrough: `kdb5_util create -r __EXAMPLE_ORG__ -s`,
`kadmin.local` followed by lines like `kadmin.local: addprinc ...` (typed
INTO the program, not shell), `kinit`.  stdin is closed, so nothing hangs;
the phase fails loudly instead of silently doing nothing, as before.  Not in
any stack.  The fix is a "prose is not code" rule: a line `<prog>: ...`
after a bare `<prog>` line is a transcript -- comment the block.

### Small: shadow's login.defs block is not idempotent

A second configure run copies the ALREADY-edited login.defs over
`login.defs.orig`.  Harmless for login; the pristine copy is lost.

## GAP IN THIS DOCUMENT -- 1.14.180 to 1.14.238

The per-release notes for **1.14.180 through 1.14.238** are NOT in this
file.  They were written each release and are not here now; the section
below jumps from 1.14.179 to 1.14.178.  I do not know which edit dropped
them, and I am not going to reconstruct fifty-eight sessions from memory --
invented notes would be worse than an admitted gap.

Where the real record is:

  * every release's zip contains the HANDOFF.md of that release.  The
    newest zip that still has a given section is the place to read it.
  * the CODE carries its own reasons: every fix in that range went in with
    a comment naming the failure it came from, and
    `test_lfs_crosschain.sh` carries an assertion per fix with the release
    number in its comment.  `grep -n '1\.14\.2' test_lfs_crosschain.sh`
    lists them in order and is a usable index of what changed and why.

What that range covered, from the assertions, in one line each: the
swallowed-failure dialects; the stale-destination and cmake-destination
repairs; job counts reaching make/cmake/cargo/ninja; the `[all]` section;
media.stack and `include`; avoid.stack and every stack including it;
app-users.conf with create-or-setup and the PAM script; `env --system`;
librice; the version marker; and the per-package `book =` override.

## This session (1.14.179) -- lfsconf is now lfs-config, and it installs

It was `lfsconf`, living inside the repo it managed: the repo carried a copy
of the tool, the tool had no version anyone could compare with the others,
and `make install` did not know it existed. It is `lfs-config` now, on the
Makefile's TOOLS line -- so install, uninstall, the stamp file and the chroot
refresh all pick it up with no second edit.

**The point of it is the other machine**, and that half was missing:

- **The repo records whose config it is** (`repo-user`). A directory's owner
  answers that only on the machine that made it; cloned elsewhere it is
  whoever ran git, while every `~` path and every owner field still means the
  original user.
- **`lfs-config install [--as USER]`** maps the recorded user to this one
  (`n76310:n76310` -> `chris:chris`), expands `~` to the target's home,
  refuses a user that does not exist here, and **keeps what it replaces** as
  `<path>.orig-<timestamp>`.
- It does NOT rewrite file contents. It lists the tracked files that still
  mention the old name, because a username inside a config file may be a
  path, a group, an SSID comment or a mistake, and only the reader can tell
  which. The suite fails if a `sed -i` ever appears there.
- **`lfs-config init`** makes the repo. Creating one used to be a side
  effect of every command -- `--help` in a directory with no repo wrote a
  manifest into ~/LFS/lfs-config and printed two errors before the help.

Tested end to end: collected as n76310, installed as chris, owner mapped,
original kept, the one file mentioning n76310 named.

## Previous session (1.14.178) -- the gate decides, the loop acts

    # /usr/share/doc/libtiff-4.7.1/tiff is p_libtiff's own output ...
    #   removing it so this install can replace it
    ! libtiff FAILED ... gate: recognised, rounds run: 0

The repair did exactly the right thing and the package failed anyway. I
called it from the GATE -- the code that decides whether a retry is worth
attempting -- so the directory was removed before the retry loop started,
and the loop counts only what IT fixed. Nothing re-ran the phase, and the
obstacle was already gone.

The gate now only greps for the message; `_clear_stale_dest` runs inside the
loop beside the other repairs, and setting `_fixed_something=1` is what
causes the retry. A second round finds the path gone and returns 1, so the
loop breaks instead of spinning.

Two things this cost, both now asserted:

- a repair called from the gate is a bug in itself: block 375 fails if
  `_clear_stale_dest` appears with `_perm_ish=1`.
- **`_slice_fn` stops at the first line starting with `}`**, and cmd_build is
  1700 lines with several of those -- so two assertions were matching against
  an empty slice and passing. They grep the file now. A test that cannot fail
  is worse than no test.

Resume: `packagemanager late-deps --rebuild --run` -- 45 left, and libtiff
should clear itself and carry on this time.

## Previous session (1.14.177) -- the repair failed the build it was repairing

    /usr/bin/lfs-helper: line 5914: user: unbound variable
    update failed for git (exit 1)

git's install had just finished -- every hardlink, every alias, 345 files
tracked. Then yesterday's repair hook, `_clear_stale_dest "$log" "$user"`,
read a variable that does not exist: `cmd_build` calls the package user
`owner`, and `set -u` turned a successful install into a failed one with a
line number and no explanation.

Two fixes, and the second is the rule:

- `${owner:-}`, which is what that function calls it.
- `_clear_stale_dest` returns 1 on an empty user instead of running. **A
  repair must not be able to fail the thing it is repairing**: it runs after
  something already went wrong, so anything it does must be safe when its
  inputs are not what it expected.

Block 375 asserts both, and that `cmd_build` never reads `$user` at all --
checked by putting the bug back and watching two assertions fire.

Resume: `packagemanager late-deps --rebuild --run`.  git is installed
(the install completed); it will be re-checked and skipped or redone
quickly.

## Previous session (1.14.176) -- a book command that works once

The rebuild pass stopped on libtiff, 38 packages from the end:

    mv: cannot overwrite '/usr/share/doc/libtiff-4.7.1/tiff': Directory not empty

Nothing was wrong with the system. libtiff's page moves its html docs into a
versioned directory; the first install creates that directory, and the
second cannot move onto it. The destination was **the package's own output
from last time**, and a reinstall means replacing it -- but the repair gate
did not recognise the message ("gate: did not recognise this failure, rounds
run: 0"), so a 38-package pass stopped on a directory the package itself had
put there.

`_clear_stale_dest` reads `cannot overwrite '<path>'` out of the log and
removes that exact path -- **only when the package being installed owns
it**. A directory owned by anyone else is a conflict, not stale output, and
deleting it would be the worst repair available: that case warns and leaves
it. Proved on real text in block 375, all three outcomes (own output
cleared, other owner refused, unrelated failure untouched).

Resume with:

    packagemanager late-deps --rebuild --run

libtiff will be retried from its install phase; what already succeeded is
recorded and does not repeat.

## Previous session (1.14.175) -- the help was two lists, both stale

No, it was not up to date.

- The grouped `packagemanager --help` -- the part a reader actually uses --
  had no `stack`, `probe`, `late-deps`, `reclaim`, `bootstrap` or `env`.
  `stack` is the primary command of this tool. Two new groups now: "a whole
  environment at once" and "features, not files".
- The module docstring kept a **Roadmap** marking check, search,
  dependencies, install, remove and reload-pkg-list as `[TODO]` -- all six
  implemented releases ago -- and none of the twenty commands added since
  appeared at all. Replaced by a pointer to `--help` and the two design
  questions that really are open.
- `lfs-helper --help` was missing `undone`, `sort-users` and `check-login`,
  and said nothing about the chroot build's own steps (init-accounts,
  establish-ownership, seal-install-dirs, install-profile,
  repair-adoption). They are listed as what they are: dispatched by
  build-all, and `lfs-helper list` names them.

Block 375 now asks ARGPARSE for the command list -- it prints one when given
a bad command -- and requires every name to appear in the grouped help.
A list of commands maintained anywhere but beside the commands goes stale
silently; this one now cannot.

## Previous session (1.14.174) -- audiornnoise needs no second git entry

It is in gst-plugins-rs already: the element lives in **gst-plugin-audiofx**,
not in a plugin of its own, so it is one more `-p` on the entry added in
1.14.172 rather than a new checkout. Its noise model is the nnnoiseless
crate, vendored by cargo, so there is no system library to install first.

The probe grew with it -- `webrtcsink && audiornnoise` -- and `check webrtc`
lists audiornnoise among the optional rust elements, with a line saying what
it is for (noise suppression for a microphone in a call).

Three assertions in block 376 that came out of writing this:

- an element named in a probe must be asked for by some `-p`, or the check
  tests something nothing builds;
- `audiornnoise` must NOT appear as `-p gst-plugin-audiornnoise`, which is
  the mistake that looks right and fails before anything builds;
- the build and install lines must ask for the SAME plugin set -- a plugin
  compiled and not installed is the most confusing outcome available
  (checked by removing audiofx from the install line and watching it fail).

## Previous session (1.14.173) -- a plugin is a shared object

The first real gst-plugins-rs run compiled everything (5m40s, four plugins)
and died installing a STATIC library:

    failed to copy `.../libgstrsrtp.a` to `/usr/lib/gstreamer-1.0/libgstrsrtp.a`
    Permission denied (os error 13)

Two separate faults, and neither was the permission:

- **cargo-c installs a .a as well as a .so by default.** Nothing loads a
  static GStreamer plugin. `--library-type cdylib` on both the build and the
  install line, and the file that failed is never produced.
- **The repair ran ZERO rounds** ("gate: recognised, rounds run: 0") because
  cargo names the destination in BACKTICKS, on the line above the reason --
  no quotes, and no "Permission denied" on the same line, so the path
  extractor found nothing while the box still said "grant access and retry".
  It now recognises `failed to copy ... to \`<path>\`` and offers the
  destination's directory; asserted against that exact text.

/usr/lib/gstreamer-1.0 is `p_gstreamer10:nimgnu_gst`, so the .so still needs
the group -- which the repair can now grant by itself, in one round.

    packagemanager stack sway --only gst-plugins-rs --run

The compile is cached, so the retry is the install step only.

## Previous session (1.14.172) -- gst-plugins-rs, and what it is honest about

Added to sway.stack at entry 124: after gst10-plugins-bad and gst10-libav,
which it builds against, and before webkitgtk. cargo-c is already installed
(librsvg pulled it in), so nothing new is needed to build it.

It is NOT a BLFS page, so three things that a book page would settle are
ours, and each is stated where the entry is -- the suite checks that the
statements are there:

- **`ref=main` is not a pin.** Upstream tags 0.14.x for GStreamer 1.28, but
  that pairing is unverified from here, so the entry follows main rather
  than claiming a tag that may not match. Pin it once a build succeeds: the
  ref that worked is the one to write down.
- **It downloads crates at build time.** There is no offline mode, so this
  entry cannot be part of a build that has no network.
- **The plugin list is a choice.** Four are named -- webrtc (webrtcsink and
  webrtcsrc), rtp, dav1d, gtk4 (gtk4paintablesink). All of gst-plugins-rs is
  enormous and mostly irrelevant here. Add with another `-p`.

`have=/usr/lib/gstreamer-1.0/libgstrswebrtc.so`, and
`expect="gst-inspect-1.0 webrtcsink"` -- an element again, not a file.

`check webrtc` reports webrtcsink, webrtcsrc and gtk4paintablesink as
OPTIONAL (`->`, not `!!`): the plugin set is not a BLFS page and not
everyone builds it, so its absence must not fail a stack. Verified by
deleting the network warning from the stack and watching the suite fail.

## Previous session (1.14.171) -- the advice was a loop

`stack sway --only sdl3 --run` on an INSTALLED package runs `install`, which
answers "Nothing to do -- everything is installed and up to date". The expect
probe then failed and the tool recommended... the same command. Four bugs in
one screen:

- **The suggested command could not work.** A stack entry does not rebuild an
  installed package. The expect= failure now prints
  `packagemanager update <pkg> --reinstall --regenerate --run --yes`
  (`_rebuild_cmd`, the one place that knows this) and says plainly that
  re-running the entry will not help. `probe` had the same mistake for the
  installed case.
- **And it named a stack that does not exist**: `stack sway.stack --only ...`
  -- `os.path.basename(path)` without dropping the suffix, while the probe
  path next to it stripped it correctly.
- **"NOT recorded as done, so the next run rebuilds it" was false** for an
  installed package. Removed; the truth is in its place.
- **The newer-stack notice argued against itself**: `(149 entries, this file
  has 149)` for two files differing in every entry's options. It reports
  added/removed lines now, and says when the entry count is unchanged so the
  difference is inside the entries. Also `--take-new` said "149 entries now"
  two lines above a header reading "(62 entries)" -- one counts file lines,
  the other the buildable plan. One measure, one word.

For sdl3 on the machine, after `make install` and taking the stack again
(the glob fix is in the shipped file):

    packagemanager probe sdl3
    packagemanager update sdl3 --reinstall --regenerate --run --yes

## Previous session (1.14.170) -- four probes pass; both failures were misreported

With the stacks taken, `probe` runs: **ffmpeg has ALSA, opusenc, v4l2src,
vp8enc, webrtcbin, dtlssrtpenc and srtpenc are all there** -- the WebRTC
chain and the earlier ALSA work came out right. The two failures were both
described wrongly:

- **gst10-libav is not installed at all** (it was missing from the stack
  until 1.14.167), and the report said "the feature is NOT in the installed
  package" -- which sends the reader looking for a build option. A probe
  failure now checks for `pkg.lst` and says NOT INSTALLED, with "build it"
  rather than "rebuild it".
- **The sdl3 probe named one path.** SDL3 installs `libSDL3.so.0.<n>` and
  the bare `libSDL3.so` symlink is not always there, so the probe could fail
  for a reason that has nothing to do with ALSA. It globs now. A failing
  probe also prints its own first line of output, because a probe can be
  wrong about a path as easily as a package can be wrong about a feature.

On the machine:

    packagemanager stack sway --only gst10-libav --run   # not built yet
    packagemanager probe sdl3                            # after make install
    # if it still fails, sdl3 really was built before alsa-lib:
    packagemanager stack sway --only sdl3 --run

Note the take-new also brought `cfg power` and `check net-wifi` into the
stacks as unbuilt entries -- both are read-only or root-only steps and can
be run with `--only`.

## Previous session (1.14.169) -- "no probes" was the wrong half of the answer

`packagemanager probe` on the machine: *no expect= probes in the stacks*.
True, and useless -- the probes are in the SHIPPED stack files, and an
edited stack is never overwritten, so they arrived as
`/etc/pkgusr/stacks/sway.stack.new`. The tool carried probes no installed
stack had, and the message read as "nothing to check".

It now looks for `*.stack.new` carrying `expect=` and says so, with the
command to take each one. Failing that, it says probes live in stack files
as `expect="..."` and that an older stack has none -- rather than leaving the
reader to conclude everything is fine.

**On the machine**, before probing anything:

    packagemanager stack sway --take-new       # then network, services
    packagemanager probe

The whole `.new` mechanism remains on the deferred list -- three functions
move stack files and it still surprises people.  This is the second time a
feature was invisible because the stack carrying it was sitting beside the
one in use.

## Previous session (1.14.168) -- "+0 day(s)" was the whole bug, filed as fine

`late-deps ffmpeg --why` came back clean on every encoder (x264, x265,
libvpx, aom, svt-av1, opus, lame, fdk-aac, dav1d -- all days earlier) and
showed one line that should have stopped the eye:

    recommended  alsa-lib-1.2.15.3   -> alsa-lib, built +0 day(s) relative to it

A day of slack was chosen because pkg.lst is rewritten by reload-pkg-list
and --clean, so packages from one run differ by minutes. But alsa-lib a few
HOURS after ffmpeg is the original bug exactly, and the slack filed it as
fine. An hour covers the rewrite noise; the report prints hours below a day,
and marks a gap under six as "same session: only a probe can settle it",
because two packages built in one session cannot be ordered by mtimes at
all.

`packagemanager probe` is that answer: it runs every `expect=` in the
installed stacks against what is installed, and a failure names the rebuild.
Timestamps are evidence, a probe reads the artifact.

    packagemanager probe            # all of them
    packagemanager probe ffmpeg     # one

## Previous session (1.14.167) -- gst10-libav was in no stack

Right: nothing built it. It carries the ffmpeg-backed decoders (avdec_h264,
avdec_aac and the rest), so without it H.264 -- most video on the web -- is
decoded by nothing, and the symptom is a black frame rather than an error.

`book gst10-libav` now sits after ffmpeg (entry 1b) and gst10-plugins-base,
which it needs, named as an entry rather than left to a dependency plan so
that stays true. Resulting order: ffmpeg 90, base 116, bad 122, **libav
123**, webkitgtk 125, mpv 126.

Its probe is an element, for the same reason as the others: the package
installs libgstlibav.so either way, and whether `avdec_h264` registers
depends on what ffmpeg was built with -- the thing that was wrong about
ffmpeg and ALSA. `check webrtc` reports it too, so a missing decoder shows
up beside the camera and the microphone.

Block 376 asserts both the order and the probe, and names it as MISSING when
the entry is absent (checked by deleting the line).

On the machine: `packagemanager stack sway --only gst10-libav --run` after
the reclaim and the rebuild pass.

## Previous session (1.14.166) -- repair the chown, not one package at a time

The rebuild pass stopped on glib2 with the SAME cause as gst-plugins-bad:
`/usr/include/glib-2.0` is `p_linux-headers`, from lfs-kernel's old
`chown -R "$_hacct" /usr/include`. The whole include tree is that package's,
so every package that ships a header fails to reinstall. The tool fix
(1.14.158) stops it happening again; the machine needs the ownership put
back.

`packagemanager reclaim` was the right repair but took a named list, and
finding the victims means finding them first. It takes `--all` now: every
installed package, checked against its own pkg.lst, and a package with no
manifest is skipped quietly rather than reported as an error ninety times.

**The repair, in order:**

    packagemanager reclaim --all --run       # ownership back, from manifests
    lfs-helper verify --fix                  # groups, modes, install dirs
    packagemanager late-deps --rebuild --run # resume; glib2 first again

Tested against the exact shape: a directory and a file under
/usr/include/glib-2.0 owned by p_linux-headers but recorded in p_glib2's
manifest -- both returned, directory included.

Also: `_slice_def` (slicing a python def for the suite's assertions) was
defined inside one block and used by another, where it returned nothing and
made two assertions pass vacuously. It is in the preamble now, beside
`_slice_fn`.

## Previous session (1.14.165) -- the optional edge is the whole point

The clusters came out right (freetype2+harfbuzz before fontconfig and cairo,
libdrm+libxcb before mesa, base before bad), and one thing was still
backwards: `mpg123` was rebuilt BEFORE `pulseaudio`, and mpg123's missing
feature IS pulseaudio. The order graph was required+recommended, which are
the edges that break a BUILD -- while the edges this whole pass exists for
are the optional ones.

The rebuild order now uses required + recommended + optional. That makes the
graph much more cyclic, which is honest rather than convenient, and the SCC
pass already handles it; inside a component the strong edges still decide,
because those are the ones that fail a build rather than a feature.

`--why` earned its keep immediately: libxcb RECOMMENDS mesa and mesa
REQUIRES xorg7-lib and libdrm, so libxcb/mesa are one genuine cycle -- the
plan puts libdrm and libxcb before mesa, which is the best an ordering can
do there. It also showed the unresolved names are what they should be:
Doxygen, libunwind, lm-sensors, Valgrind -- packages that are not installed.

## Previous session (1.14.164) -- order the clusters, not the nodes

Still wrong: freetype2 and harfbuzz came out LAST, after fontconfig and
cairo, which both require freetype2. The cycle-break picked one node and then
went back to the ready scan, which strands the rest of the cluster at the
end -- picking fontconfig out of the cluster made everything that depended
on it ready, and freetype2 was left over.

A cycle has to be ordered as a UNIT. Tarjan's strongly connected components,
computed iteratively (this graph has 400 nodes, so recursion is not an
option), condensed into a DAG that sorts by construction; inside a component
the rule is unchanged, least dependent and most depended on. The
freetype2/harfbuzz component now comes out before fontconfig and cairo,
asserted in block 375 on that exact shape.

`late-deps --why <pkg>` prints the edges actually used for a package -- what
each dependency resolved to, how many days apart they were built, and which
names resolved to nothing. When a position still looks wrong, that is the
output to read: an edge that does not resolve is invisible to the sort.

## Previous session (1.14.163) -- a cycle broken alphabetically is not an order

Still wrong, and visibly: `gst10-plugins-bad` before `gst10-plugins-base`,
`cairo` and `fontconfig` before `freetype2`. Those are CLUSTERS with no entry
point -- base needs mesa, mesa needs libxcb, bad needs base -- so the
topological sort ran out of ready nodes and the fallback was
`sorted(left)[0]`. Alphabetical order produced exactly the mistake the plan
exists to prevent.

The pick is now "least dependent, most depended on": fewest unmet
dependencies inside the cluster, then the most packages waiting for it. base
beats bad (bad needs base, nothing needs bad); libxcb beats mesa. And the
cycle is NAMED in the output, with the note that a cycle can need two passes
-- breaking one silently makes the second pass look like a failure.

Block 375 asserts it on the failing shape itself: three packages in a real
cycle, and base must come out before bad.

Also: "103 dependency names could not be matched" read as 103 problems. It
now says what it means -- a name that matches no INSTALLED package is
usually one that is not installed, and a package that is not there cannot
have been built after anything. A name you know IS installed appearing there
is the interesting case, and worth reporting.

## Previous session (1.14.162) -- the order was wrong, and the 119 explain why

"Are we sure about the ordering?" No, and the tool had already said why in
its own last line: *119 dependency names could not be matched to a package*.
An edge that does not resolve is an edge that does not exist, so the
topological sort ran on what was left -- and put `gst10-plugins-bad` before
`gst10-plugins-base`, which it REQUIRES, and `fontconfig` before
`freetype2`.

The mapping was being guessed by normalising strings: a dep is written as
the page TITLE (`gst-plugins-base-1.28.1`, `FreeType-2.14.1`), a package
directory is the page ID (`gst10-plugins-base`, `freetype2`), and no amount
of lowercasing bridges that. Every script already records `name_version` --
the tarball base, which IS the title. `_dep_index` builds the mapping from
that, and both cases now resolve (asserted in block 375 against a real
resolve, not a grep).

Two more, from the same run:

- **`--reinstall` is not a question about versions.** With no recorded
  version, `update curl --reinstall` answered "nothing to update, 1 it
  cannot judge" and did nothing -- for 28 packages whose records predate the
  tool. `--reinstall` now plans the rebuild regardless of what is recorded.
- **The rebuild order uses required + recommended.** mesa RECOMMENDS libxcb,
  so ordering by `required` alone rebuilds mesa against the old libxcb.
  Cycles are expected on that graph and are broken by picking one.

Re-run `late-deps` after installing this: the order will differ, the
unmatched count should drop a long way, and what is left in it is worth
reading.

## Previous session (1.14.161) -- there is no host any more

The machine boots on its own now, and packagemanager still printed, before
every single command:

    These tools differ from the copies on the host: blfs, lfs, ...
      On the HOST, run:  lfs build-system sync-tools --run

`/usr/share/lfs/tool-stamps.json` is written by `lfs build-system
install-tools`, which runs on a host against a chroot. After the system
boots, `make install` on the machine itself replaces the tools and nobody
updates the stamp -- so all seven "differ", and the advice names a host that
no longer exists.

- `make install` writes the stamp now: it records what is installed, so
  whoever installs it owns it.
- The check returns early unless it is actually in a chroot
  (`/proc/1/root` is not this root). No outside, nothing to be behind.

On the machine: `make install` from the repo once, and the warning goes for
good. `sync-tools` remains correct for the case it was written for -- editing
the tools on a host and refreshing a chroot.

## Previous session (1.14.160) -- the rebuild pass rebuilt nothing

Two bugs in 1.14.159, both visible in one run on the machine:

- **`install` does not rebuild.** The plan emitted
  `packagemanager install <pkg> --run --regenerate`, which answered
  "Nothing to do -- everything is installed and up to date" 28 times in a
  row -- correctly, and in a way that read like a successful pass. The verb
  that rebuilds at the same version is
  `packagemanager update <pkg> --reinstall --regenerate --run --yes`, and
  that is what `_rebuild_cmd` emits now, in the plan and in the per-package
  hint.
- **A recommended edge is still a dependency.** The cycle test walked only
  `required=`, so the report advised `put mesa before libxcb` -- and mesa
  needs libxcb; BLFS lists that edge as recommended. Same for cairo -> glib2,
  which is why glib2 showed up as orderable. Advice that cannot be taken is
  worse than none, so the "does an order exist" walk uses
  required + recommended.

Also widened the build-tool list (mako, setuptools, wheel, hatchling,
pytest, gi-docgen, gperf, unifdef) -- those were showing as missing features.

## Previous session (1.14.159) -- three answers, not one list

`late-deps` on the real machine returned 40 packages in one list, and they
are not one problem:

- **An order exists** (ffmpeg/alsa-lib, gst-plugins-bad/libnice, mpg123,
  libheif, pipewire, sdl3, v4l-utils): the dependency does not need the
  package, so it can be built first. Each line now says
  `in the stack: put alsa-lib, sdl2 before ffmpeg` -- a stack edit, fixed
  for the next machine.
- **No order exists** (glib2/cairo+dbus, libxcb/mesa, xwayland/mesa,
  xorg7-lib/dbus): the dependency REQUIRES the package. cairo cannot precede
  glib2. The only fix is a second pass, and saying "move it earlier" would
  be advice that cannot be taken. Detected by walking each package's own
  `required=` list.
- **Documentation and build tools** (graphviz against six packages,
  docutils, ruby, git, fcron, cython): rebuilding gains documentation, not
  features. Summarised in one line; `--include-docs` to see them.

`late-deps --rebuild` prints the plan in DEPENDENCY order -- rebuilding a
library after the thing that links it means doing it twice -- and
`--rebuild --run` carries it out, stopping at the first failure with what is
left. A finished stack run now ends by naming the question, because a second
pass is part of the job rather than an afterthought.

For the machine: `alsa-lib` before `ffmpeg`/`sdl3`/`v4l-utils`/`pipewire` is
already the stack's order since 1.14.156, so those entries only need the
rebuild. The circular ones stay circular -- they need the second pass on
every fresh build, which is what the reminder is for.

## Previous session (1.14.158) -- one line owned every header on the system

gst-plugins-bad could not install `mse-enumtypes.h` into
`/usr/include/gstreamer-1.0/gst/mse`, because that directory belonged to
**p_linux-headers**. The repair handed it one file per round; after three
rounds the bundled-copy heuristic concluded meson was vendoring
linux-headers. Every step of that reasoned correctly from a wrong fact, and
the wrong fact was one line in `lfs-kernel`:

    chown -R "$_hacct:$_hacct" /usr/include

A package owns what it INSTALLED, not the directory it installed into.
`make headers` output is now listed with `find -printf '%P\n'` before the
copy and only those paths are chowned; `/usr/include` itself stays root's,
because every package that ships a header shares it.

**Repair on the machine** (the ownership is already wrong there):

    packagemanager reclaim gstreamer10 --run
    packagemanager reclaim gst10-plugins-base --run
    packagemanager reclaim gst10-plugins-bad --run
    packagemanager install gst10-plugins-bad --run --regenerate

`lfs-helper fix-ownership --run` is the wider net if other packages' headers
were taken too -- everything under /usr/include that is not a kernel header
is suspect on that machine.

### packagemanager late-deps

The audit the last two sessions kept needing. Every generated script records
the page's own required/recommended/optional lists; every pkg.lst is written
when the install finished. So: which packages were built before something
they can use?

    packagemanager late-deps              # all of them
    packagemanager late-deps ffmpeg       # one
    packagemanager late-deps --kind recommended,optional,required

It reports the gap in days and the rebuild command, ignores gaps under a day
(pkg.lst is rewritten by reload-pkg-list, so packages from one run differ by
minutes), and counts the dependency names it could NOT match to a package --
a silent miss would under-report exactly what is being looked for. Tested
against a synthetic tree reproducing both the ALSA and the WebRTC cases.

## Previous session (1.14.157) -- a library is not a plugin

The browser: "GstWebRTC plugin not found." gst-plugins-bad *is* installed,
`verify` is clean, and `libgstwebrtc-1.0.so` is in its file list -- because
that library is always built. The **webrtcbin element**, which is what a
browser loads, is compiled only if libnice was there at configure time. Their
`p_gst10-plugins-bad/install_last` says `generated by blfs 1.14.43`: built
long before the WebRTC block was added to the stack, so libnice did not
exist yet. Same shape as the ALSA bug, one level further in -- the artifact
that proves the feature is an entry in the element registry, not a file.

- `opus` and `libvpx` are stack entries now, before gst10-plugins-base and
  -good: a call negotiates Opus and VP8, and both plugins are autodetected.
- `expect=` probes on all three gst entries, by element:
  `gst-inspect-1.0 webrtcbin && dtlssrtpenc && srtpenc` for -bad,
  `opusenc` for -base, `v4l2src && vp8enc` for -good.
- **`check webrtc`** (`stacks/webrtc.sh`): the whole chain in one report --
  eight elements with the library each needs and the command that rebuilds
  it, the .pc files, /dev/video* and the video group, what
  `p_webkitgtk/install_last` was built with, and a warning when a package's
  script is OLDER than `nice.pc` (built before its dependency existed --
  exactly this bug, detectable from mtimes).
- machine.conf gained a commented `[gst10-plugins-bad]` block: setting
  `webrtc = enabled` turns silent autodetect into a build failure. Commented
  because the option NAMES are machine-checkable, not memorable -- it says
  how to confirm them against the source on disk.

Fix on the machine: `packagemanager stack sway --only gst10-plugins-bad --run`
(libnice, libsrtp and usrsctp are installed now, so it picks them up), then
`--only webrtc --run` to confirm. webkitgtk does not need rebuilding for the
element -- the plugin is loaded at run time.

## Previous session (1.14.156) -- ffmpeg and SDL3 without ALSA

Both autodetect ALSA, and both were built before alsa-lib existed. `book
alsa-lib` sat at entry 7, while ffmpeg is built inside **mesa's** plan
(entry 2) and SDL3 inside gstreamer's. They configured cleanly, installed
cleanly, passed `have=`, and had no sound. Nothing failed, so nothing said
so.

The stack already stated the rule, for harfbuzz: an optional dependency of
something built inside a plan can only be placed by ENTRY ORDER, because a
plan builds its own tree in the book's order, not the stack's. It was simply
not applied to audio.

- `book alsa-lib` is entry 1b now, before mesa. `ffmpeg` and `sdl3` are
  named as entries there too, so they are built in this order rather than
  wherever a plan happens to reach them.
- **`expect="<shell>"` on a stack entry**: run after the entry installs, and
  it must succeed. A failing probe does NOT record the entry as done, so the
  next run rebuilds it. Two are shipped:
  `ffmpeg -hide_banner -devices | grep -qw alsa`, and for SDL3 (which
  dlopens libasound rather than linking it, so ldd says nothing)
  `strings /usr/lib/libSDL3.so | grep -q libasound`.
- Fix on the machine: `packagemanager stack sway --only alsa-lib --run`
  (already built -- it will say so), then
  `--only ffmpeg --run` and `--only sdl3 --run`. Anything else that wanted
  ALSA and was built early -- mpv, pipewire, gstreamer -- is worth the same
  treatment; `--only <name> --run` each.

Block 375 of the suite asserts the order out of the stack file itself, and
fails when alsa-lib is moved back after ffmpeg (checked both ways).

## Previous session (1.14.155) -- a package is not a service

The network stack ran on a second machine and stopped at 9 of 9:

- **`install-service-dhcpcd` was missing from blfs-bootscripts.** The dhcpcd
  package installs no service script; `/lib/services/dhcpcd` comes from that
  target, so `SERVICE=dhcpcd` and the wpa hand-off had nothing to run.
  Adding `book dhcpcd` in 1.14.153 was half the job. Re-run
  `packagemanager stack services --only blfs-bootscripts --run`.
- **`check net-wifi` failed the stack for the user's own files.** No
  /etc/sysconfig/ifconfig.wlan0 is not something the stack was ever going to
  write -- it holds an SSID. Two levels now: `!!` is the stack's and exits 1,
  `->` is yours and does not. The step completes and still lists the work.
- **Two contradictory lines about one file.** It said
  `wpa_supplicant-__wifi0__.conf has no psk` and, two lines later, that it
  `holds a key and is world-readable`. The permission warning is now tied to
  actually holding a key, and a `__placeholder__`/example/template name is
  reported as a template to copy rather than a broken config.

## Previous session (1.14.154) -- power as a group, and two dead udev rules

The reference machine delegated halt/poweroff/reboot/pm-suspend by hand:
`4550 root:nimgnu_power`, plus a boot script re-applying modes on
/sys/power/state because /sys does not survive a reboot. That is the same
shape as `seatd-<user>` and it was in no stack. It is `cfg power` in
services.stack now (`stacks/power.sh`): the group (from `collector_prefix`,
or `POWER_GROUP`), the desktop user's membership read back afterwards, the
setuid bits with the mode confirmed, and **one** boot script in
`/etc/rc.d/init.d/power-perms` symlinked into `rcsysinit.d` -- the machine
had a second full copy under `rc3.d`, which is a second place to edit.

Two pieces of that setup could never have worked, and both looked like
configuration that did:

- `SUBSYSTEM=="power", KERNEL=="state", MODE="4550"` -- /sys/power/state is a
  kernel attribute with no uevent, so udev is never asked about it. And the
  mode is wrong twice: setuid is meaningless on a sysfs file, and 550 has no
  write bit, so a group member could not write `mem` to it even if the rule
  had applied. The boot script is what does the work, and it uses 0660.
- `ACTION=="add", KERNEL=="bootlog", OWNER="nimgnu_bootlog"` -- /run/bootlog
  is an ordinary file the bootscripts write, not a device. No device, no
  match, no owner ever applied: **the `nimgnu_bootlog` account is not needed
  and never was.** Where the boot log goes and who may read it is `BOOTLOG`
  in /etc/sysconfig/rc.site.

`power.sh` reports both if it finds them in /etc/udev/rules.d, and does not
delete anything.

## Also this session (1.14.153) -- dhcpcd was never in the stack

`wlp3s0` exists, so 7.2.4 booted and the driver found its firmware. The link
would not go anywhere because **nothing in any stack installs a DHCP
client** -- the network stack had wpa_supplicant, libnl, libmnl, libnftnl,
iptables and net-tools, and `lfs config network dhcp` deliberately writes no
static interface files *because* a client from BLFS is supposed to follow.
Nothing followed. `book dhcpcd` is in `network.stack` now.

Beside it, `check net-wifi` (`stacks/net-wifi.sh`): a read-only report of
the five separate things that each produce "wifi does not come up" --
missing client, missing `ifconfig.<iface>`, a file named for the wrong
interface, missing per-SSID config, or a `SERVICE=` no installed script
implements. It reads the wireless interface names out of `/sys/class/net`
(a file called `ifconfig.wifi0` does nothing for `wlp3s0`) and the hand-off
variable out of `/lib/services/wpa` rather than remembering which release
uses which. It also flags a world-readable psk file.

The new script needed no list edits: the Makefile and the chroot refresh
both walk `stacks/` (the "derive lists" rule, already applied there).

## Also this session -- the regulatory database, and a latent failure

The run came back healthy: 686 of 723 amdgpu declarations installed, 32 of
50 iwlwifi, the four embedded blobs present, `iwlwifi-cc-a0-77.ucode` flat
where the loader wants it. One item left, and it was homework rather than a
fix:

- **wireless-regdb is now installed by the tool.** `_install_regdb` reads
  kernel.org's listing, takes the newest release, unpacks it as
  `p_linux-firmware` and installs `regulatory.db` + `.p7s` into
  /lib/firmware -- one directory, one owner. `REGDB=yes` in kernel.conf
  (default), and `--fix` does it. Tested against a local http mirror; the
  sed that parses **kernel.org's real listing is unverified** (no network to
  kernel.org from the authoring sandbox), and if it comes back empty the
  command says so and prints the two manual commands.
- **A latent failure in the shipped config.** 1.14.147 put
  `regulatory.db*` in FIRMWARE_ONLY. A pattern that matches nothing in the
  repository is an error, so the next full `lfs-kernel firmware` would have
  failed outright, blaming the pattern. Removed from the shipped value, and
  `_install_firmware` now recognises an entry that lives elsewhere and
  installs it from there instead of failing.
- **A message that contradicted the note above it.** The candidate section
  said the boot list "is the reliable one" two lines under a note saying a
  chroot's boot list is the host's. In a chroot it now says to boot this
  kernel and run it again there.

## Previous session (1.14.152) -- the chroot host is another machine

`ls` settled the wifi question: `/lib/firmware/iwlwifi-cc-a0-77.ucode` is
there, flat, 1368100 bytes -- the file 7.2.4 asked for. It is in place, and
`intel/iwlwifi/` has the -50 to -77 series beside it. Nothing more to
install for the AX200; **boot 7.2.4 and look**.

Three things the report was getting wrong about its own authority:

- **A satisfied request was skipped in silence**, so a run with everything
  in place looked identical to one that had not looked. Boot and config
  lines now print `ok ... installed now`, which in a chroot is the only
  reassuring thing on the page.
- **The candidate summary counted only what is absent.** It says "1 of 2
  declared file(s) not installed" now, so a module with most of its
  declarations present reads as such.
- **The chroot note was too weak.** The host may be another distribution on
  other hardware -- it is here -- in which case its boot log can neither
  confirm nor deny anything about this tree. And no static check can
  promise a driver will find its firmware: iwlwifi derives the name from
  the RF and CRF ids it reads off the card at run time. The report says
  both.

Still open for the machine: `regulatory.db` (wireless-regdb, not
linux-firmware) and the boot itself.

## Previous session (1.14.151) -- say what IS there

The 7.2.0 boot logs no iwlwifi firmware failure, so that kernel's wifi
firmware loaded: a cc-a0 blob is on this disk somewhere, and 7.2.4's driver
would not take it. The report said nothing about either fact. It now checks,
for every proven miss, the two things that change what you do next:

- **the same file under another path.** A `FIRMWARE_ONLY` entry keeps the
  repository's path, so `intel` installs
  `/lib/firmware/intel/iwlwifi/iwlwifi-cc-a0-77.ucode`, and the loader asks
  for `/lib/firmware/iwlwifi-cc-a0-77.ucode` and nothing else. `--fix`
  copies it into place, no network and no repository needed.
- **an older firmware API installed.** `iwlwifi-cc-a0-72.ucode` present
  while the driver requires 77: the number is the API the driver demands and
  it does not fall back, so the answer is a newer checkout, not a different
  path. The line names the sibling that is there, and the newest three the
  checkout has.

`_fw_neighbours` returns the path in `_FW_LOCAL` rather than on stdout --
the first version had the caller's `$(...)` swallow the whole explanation
along with it, so the report said only "installed".

## Previous session (1.14.150) -- two bugs the chroot run exposed

The modules scan worked and printed 56 MISSING lines. Both problems were in
how that list was produced and presented.

- **`git ls-files` lies under a sparse index.** Git collapses every excluded
  directory into a single entry, so the listing was `intel/` and every blob
  under it looked absent: 56 files reported as "this checkout has no file by
  that name" while they were all in the repository. `_fw_index` now uses
  `git ls-tree -r --name-only HEAD`, which reads the commit and no sparse
  setting touches. (Reproduced here: `ls-files --sparse` prints `intel/`.)
- **A declaration is not a failure.** `modinfo -F firmware amdgpu` lists
  firmware for every chip amdgpu supports -- Vega, Sienna Cichlid,
  Aldebaran, gc_12_1_0 -- and iwlwifi lists five RF families this laptop
  does not have. All true, and the conclusion ("56 missing") was wrong: a
  driver loads what its own chip needs. `modules` lines are now collected
  per module and summarised in one line each as CANDIDATES; only `boot` and
  `config` lines are treated as things to fix. `--fix --all` installs the
  declared ones anyway.

The `boot` list stays the reliable one, which is why booting 7.2.4 and
re-running is still worth doing: it named `iwlwifi-cc-a0-77.ucode` exactly.

## Previous session (1.14.149) -- answer in the chroot

"Why not make me able to run in chroot?" -- fair. Refusing to answer where
the work happens is not an answer, and dmesg was the wrong source anyway: it
describes the boot that is running, and firmware is requested at boot, so it
can only ever report the PREVIOUS kernel's experience.

`--missing` now derives the list from three sources and labels every line
with the one that named it:

- `boot` -- the failed loads in dmesg (in a chroot, the host's; said so)
- `modules` -- every modalias under /sys/devices resolved against
  `/lib/modules/<ver>/modules.alias` (`modprobe -S <ver> -R`), then
  `modinfo -k <ver> -F firmware`. This machine's hardware, this tree's
  kernel, no boot required.
- `config` -- `CONFIG_EXTRA_FIRMWARE`, which a running kernel never
  complains about because the image already carries it.

Which kernel's modules: `VERSION` from kernel.conf first, then `uname -r`,
then the newest under /lib/modules -- and the report names it. `uname -r` in
a chroot is the host's.

Two more things the output showed:

- **`regulatory.db` is not in linux-firmware at all.** It is released as
  wireless-regdb, so "update the checkout" was advice that could never
  work. There is now a small table of firmware that lives elsewhere, with
  the URL and the two commands.
- **A nested blob with a flat request cannot be expressed in
  FIRMWARE_ONLY.** An entry is copied to the same relative path, so
  suggesting `intel/iwlwifi` for a driver asking for
  `iwlwifi-cc-a0-77.ucode` would install it where the loader never looks.
  The suggestion is now only made when the paths match, and the mismatch is
  named. Relatedly, `_install_firmware` copied a nested entry with
  `cp -a $src/$d /lib/firmware/`, dropping the directory (the deferred item
  from 1.14.147): it uses `cp -a --parents` from inside the checkout now.

## Previous session (1.14.148) -- three bugs in 1.14.147's firmware command

All three were found by the user's first real `firmware --missing --fix`, and
the first two are old rules re-broken:

- **A swallowed error became a confident wrong answer.** `git -C "$src"
  ls-files 2>/dev/null` returns nothing and rc 128 when the repository
  belongs to `p_linux-firmware` and the command runs as root (`fatal:
  detected dubious ownership`). The empty result was printed as
  "linux-firmware does not have a file by that name at all", about
  `regulatory.db`, which is in the repository. There is now one `_fw_index`,
  it passes `-c safe.directory=$src`, and a failed lookup reports UNKNOWN
  with git's message rather than "absent".
- **A check that did not know what it was measuring.** `dmesg` is a syscall
  against the running kernel, so in a chroot it works and answers about the
  host's boot. `--missing` now detects the chroot and says the list is the
  host's.
- **`local a="$2" d="/lib/firmware/$a"`** reads `$a` before that same
  `local` assigns it; `set -u` killed `_fw_place` on its first real call.
  Split into two statements.

Also: `--fix` no longer touches the sparse checkout at all. It read one blob
with `git show HEAD:<path>`, because the old path widened the checkout and
fell back to `sparse-checkout disable` -- which in cone mode would have
materialised all ten gigabytes to install one 2 MB file. And an unchanged
`FIRMWARE_ONLY` is no longer printed as though it were a fix.

Tested here: all four `_fw_place` branches (on disk, index-only,
nested-repo-path to flat-request, absent), the ownership failure, and blocks
109, 374, 375.

## Previous session (1.14.147)

- `lfs-helper setid [--run]`: the setid ledger is no longer emptied by the
  one notice that prints it. `setid` lists what was refused, checks a small
  on-disk list (su, passwd, chfn, chsh, gpasswd, newgrp, newuidmap,
  newgidmap, dbus-daemon-launch-helper) for the case where nothing was
  recorded, and `--run` chowns to root, sets the mode, and reads it back.
  `verify` now counts outstanding requests as a problem.
- The **install** wrapper records refused setid modes, against the file that
  actually landed, and only after the install succeeded. The chmod wrapper
  had done this since 1.14.82; the same rule, one of two places.
- `lfs-kernel firmware` (install firmware with no kernel build) and
  `lfs-kernel firmware --missing [--fix]`: reads the failed loads out of
  dmesg, finds each file in linux-firmware's git *index* (a sparse checkout
  has removed the very file being looked for), installs it at the path the
  driver asked for, widening the sparse checkout by that one path, and
  confirms the copy. The firmware functions were hoisted above the build to
  make this reachable without one.
- `lfs-kernel --help` derives its own slice from the header instead of a line
  range that a new command pushes out of view.
- Suite: `--list/--from/--to/--only`, a `skip()` counter, rc.site skips with
  a reason, and two new blocks (374, 375). Blocks 109, 293, 373, 374, 375,
  204 run green here; the rest of the suite was not run.

## Previous session (1.14.146)

- `BUILD.md` written; README tightened (kernel caveat was stale: it said
  nothing builds a kernel, `lfs-kernel` does).
- `lfs-helper`: the end-of-build message pointed at book 10.3 by hand;
  now points at `kernel.conf` + `lfs-kernel`.
- `stacks/sway-session.sh` hardcoded one username as the desktop user while
  `mytools.sh` read `/etc/pkgusr/desktop-user` -- two settings, one
  question.  Both now take `LFS_DESKTOP_USER` or that file, and both write
  it.  Installed copies of the stack file are unedited, so `make install`
  updates them in place.
- Not run: the regression suite (sandbox slot).  `bash -n` / `py_compile`
  and `--version` only.

## 1.14.414 -- the tree builds from the host's book, not a stale svn copy

SDL3 in the chroot: SDL3-3.4.18-upstream_fixes-1.patch 404 everywhere; svn
is at 3.4.20.  The tree had no /usr/share/blfs/config.json, so blfs picked
by init: "stable-sysv" -- which BLFS 13 does not publish -- and fell back
to "a cached book": the svn snapshot install-tools had copied, weeks old.
- lfs install-tools writes the host's BLFS default into the tree's
  config.json when the tree has none.
- blfs: falling back to a cached svn/combined book older than 3 days says
  how old it is and to `blfs set-default`.
- lfs-phases mirrors: a linuxfromscratch.org/patches/*.patch is also tried
  at patches/downloads/<stem>/ (every patch LFS published; checked: SDL3/
  exists, mixed case) and its lowercase form.

## 1.14.413 -- dangling dependency links resolved by title, in any book

The chroot's BLFS book is the stitched svn book IMPORTED from the host
(no tarball there to re-stitch), so 1.14.411 could not reach it: still
"Out-of-book / missing: libclc, profile, x7lib", mesa before libX11, and
the gl repair rebuilt mesa straight into the same x11 error.
- blfs `_resolve_deps_by_title`: after build_packages, a dep whose anchor
  is no section is matched by title (link "Xorg-Libraries" == section
  "Xorg Libraries"; numbering and trailing versions ignored); one unique
  hit replaces the anchor.  PACKAGES_FORMAT 2 rebuilds older caches;
  PLAN_VERSION 2 drops cached plans.
- the provider rebuild in _install_missing_dep is --reinstall --recursive
  (missing deps built, installed ones left alone).
- _warn_unknown_meson_opts ignores our own keys (needs, expect, book,
  __NAME__): "machine.conf [mesa]: 'needs' is not an option" was noise.
Title match tested on a mock (x7lib -> xorg7-lib, profile ->
postlfs-config-profile).

## 1.14.412 -- the dependency repair maps pkg-config names to packages

GLU: `Dependency "gl" not found` -- no package is called gl; with
machine.conf glvnd=enabled gl.pc is libglvnd's (a stack entry), else
Mesa's.  `_pc_providers` maps the common modules (gl/egl/glesv2/glx/opengl,
x11 & co, xcb-*, *proto, wayland-*, glib-2.0, gtk+-3.0, cairo, pango,
dbus-1, libpulse, alsa, vulkan, ...) to book anchors / stack entries, tried
before the name itself.  A provider that is installed but still does not
give the module (libglvnd built before the X libraries: no GLX, no gl.pc)
is rebuilt once (--reinstall), then the next provider is tried.

## 1.14.411 -- the stitched svn book: a page link is the page's section id

The new system uses the development (svn) BLFS book, stitched from the
chunked tarball.  _chunked_to_anchors turned a link to a page without a
fragment (`../x/x7lib.html`) into `#x7lib` -- but that page's id is
`xorg7-lib`.  So every "Xorg Libraries" dependency was "Out-of-book /
missing" (with docbook, profile, xorg-env), mesa was planned before libX11,
and failed `Dependency "x11" not found` (the 1.14.409 repair then guessed a
package named "x").
- build_combined_book: a first pass maps each page file name to the id in
  its first h1/h2 anchor (`_page_id`); links use that.  Tested on a two-
  page tarball: x7lib.html -> #xorg7-lib.
- COMBINED_FORMAT = 2 in the meta; ensure_book re-stitches an older
  combined book from the tarball it already has, without downloading.
- lfs install-tools copies a BLFS book (store and $LFS/sources) again when
  the host's copy is newer.

## 1.14.410 -- the missing-dependency repair knows stack entries too

mesa, pulled in by ffmpeg's plan on a fresh system, with machine.conf
glvnd=enabled: `ERROR: Dependency "libglvnd" not found (tried pkg-config
and cmake)`.  libglvnd is a `git` entry (wayland.stack), not a book page,
and that wording ("not found" without "is required but") was not matched.
_missing_dep_from_log takes both; _install_missing_dep's candidates are
book anchors AND git/tar entry names from $ETC/pkgusr/stacks/*.stack.

## 1.14.409 -- a missing library the book has is installed and retried

pango (5/30 of a fresh system's plan): meson "Dependency 'harfbuzz' is
required but not found"; the freetype<->harfbuzz cycle had let the plan
put pango first.  The failure printed `packagemanager install harfbuzz
--run --recursive` -- now lfs-helper does it:
- `_missing_dep_from_log`: meson "Dependency 'X' is required but not
  found", "Package requirements (X", "No package 'X' found", "Package 'X'
  not found".
- `_install_missing_dep`: unless pkg-config already finds X, the first of
  X, X up to [-_.], X without lib that is a book anchor (`blfs versions`)
  is installed --recursive (PM_IN_TOOL_REPAIR=1, one level), and the
  phase retried.  The gate lets these failures into the loop.
- package-fixes.conf [pango] needs = harfbuzz.
Detector tested on the four wordings; the install path not run here.

## 1.14.408 -- machine options reach every script that runs

vala failed on libgvc although package-fixes.conf has [vala]
--disable-valadoc: its script had a bare `./configure --prefix=/usr`.
resolve_script had three ways out and applied the options on two -- the
CACHED branch (a script generated earlier into script_dir, reused because
"version-keyed = safe") returned without apply_machine_opts.  Now:
- the cached branch applies them;
- the plan loop applies them again right before run_pm_install, to the
  path handed over AND the package home's copy (idempotent).
Tested: a vala-shaped script gets `./configure --disable-valadoc --prefix=/usr`,
twice applied stays once.

## 1.14.407 -- a second server for BLFS sources

Lua in the new system's chroot: www.lua.org -> "Unable to establish SSL
connection", three tries alike (its TLS vs a fresh OpenSSL, presumably).
The book mirror line is not written for the svn-combined book (version
"unknown"), so there was nothing else to try.  _pp_mirrors_for now also
offers https://ftp.osuosl.org/pub/blfs/conglomeration/<stem>/<file>
(stem = file name up to "-<digit>"); the book's md5 still has to match.
The directory naming could not be checked from here (robots).

## 1.14.406 -- removed means not installed; the Xorg env sets itself

1. `remove elogind` (user kept), then `stack sway`: "elogind 257.16
   current", "Nothing to do".  pkg.lst was deleted, but state fell back to
   install_last's name_version and the page's declared paths (/etc/elogind
   stays).  remove now renames install_last to install_last.removed (kept,
   not read) and `_forget_in_stacks` drops "<kind> <name>" from every
   progress/stacks/*.done.
2. A fresh system's ffmpeg plan refused: XORG_PREFIX / XORG_CONFIG unset.
   The script env check now writes the book's defaults (/usr and the
   standard flag list) into build.env and says so; other variables
   (QT6PREFIX, TEXLIVE_PREFIX) still stop the plan.

## 1.14.405 -- the lease lends a root /etc file the page rewrites

elogind's page overwrites /etc/nsswitch.conf ("installed in LFS ...
Overwrite the file as the root user"): root:root, claimed by no manifest,
so lease_files left it alone and configure died on Permission denied.  A
plain (not setid, not a link) root-owned file under /etc that this
package's configure_pkg writes by name is now lent for the phase even
without a manifest claim; lease_settle gives root its ownership back.

## 1.14.404 -- blfs script v20: no dangling && before a closing brace (elogind)

elogind's configure_pkg ended with `cat > /etc/nsswitch.conf << "EOF" &&`,
its heredoc, and only comments after: `syntax error near unexpected token
}'.  _repair_dangling_operators counted the heredoc body and terminator as
"an active line after it".  It now marks command lines first (heredoc
bodies/terminators are not) and judges by those.  SCRIPT_VERSION 20 so
pristine scripts regenerate.

## 1.14.403 -- webcam: vcam gets the desktop session's environment

Started from the script, vcam's screen capture fell back to X11 ("ffmpeg
x11grab") and showed nothing; started by the user it worked.  su from root
gives a bare environment -- no WAYLAND_DISPLAY.  `session_env <user>` copies
WAYLAND_DISPLAY, XDG_RUNTIME_DIR, DISPLAY, SWAYSOCK, DBUS_SESSION_BUS_ADDRESS,
XDG_SESSION_TYPE, XDG_CURRENT_DESKTOP from /proc/<pid>/environ of the
user's sway (or any process of theirs that has WAYLAND_DISPLAY) into
`env ... vcam`.  No session: says so, starts without screen capture.

## 1.14.402 -- webcam: su, not runuser

`webcam enable`: "runuser: command not found" -- LFS builds util-linux
with --disable-runuser.  vcam now starts via `su -s /bin/sh <user> -c
"cd / && exec setsid vcam ..."` (Shadow's su), in the background.

## 1.14.401 -- `stack <entry>` says which stack holds it

`packagemanager stack mytools`: "no stack file".  mytools is the `cfg
mytools` line of services.stack.  cmd_stack now scans the stacks for an
entry of that name and prints `packagemanager stack <stack> --only <name>
--run`; a name from install_mytools' SOURCES (webcam) points at mytools.

## 1.14.400 -- `webcam start` loads the modules if they are not

`webcam start` with nothing loaded: "no camera at /dev/video1" and no
/dev/video* at all.  start now loads the modules first (cam_Modules) when
uvcvideo/v4l2loopback are not in lsmod; the no-camera message lists the
video devices there are, or says there are none.

## 1.14.399 -- `webcam enable` starts vcam

stacks/mytools/webcam: after the modules, `enable` starts vcam (if it is
installed) as the desktop user (SUDO_USER, else /etc/pkgusr/desktop-user)
via runuser+setsid, waiting up to 5 s for the camera ($VCAM_IN, default
/dev/video1) to appear; log /tmp/vcam-<user>.log.  `disable` stops vcam
first (it holds the devices).  `start`/`stop` now run/stop vcam alone,
`status` shows modules, devices and vcam.  Options: /etc/sysconfig/vcam
(VCAM_ARGS, VCAM_IN).  Not run here (no camera).

## 1.14.398 -- mytools: webcam and microphone switches

The user's /sbin/webcam and /sbin/microphone (modprobe on/off for
v4l2loopback+uvcvideo and the AMD ACP mic modules) ship verbatim in
stacks/mytools/; install_mytools gets a `file` kind (a file next to the
script, from $PKGUSR_ETC/stacks/mytools) and installs both to /usr/sbin.
On the host the hand-placed root-owned copies must go first (sticky dir).

## 1.14.397 -- TUN=m by default

Asked.  kernel.conf CONFIG_SET and `lfs-kernel enable tun` now TUN=m; the
comments (kernel.conf, enable table, network.stack) say to add `tun` to
/etc/sysconfig/modules, since nothing on SysV loads it otherwise.

## 1.14.396 -- `overview` (alias `where`) in packagemanager, lfs and blfs

Asked: "hard to memorize where everything is stored and what is set", and
whether BLFS is patched to SysV on the fly (it is not).  `packagemanager
overview`: tool versions, the machine's init, which book is used for what
(LFS build book -- a lfs-sysvbook graft when -sysv on 13.x --, LFS core
packages, BLFS) with an explicit note when the BLFS book is the systemd
edition on SysV (used as written, systemctl skipped, `blfs diff-init`),
every settings file and store with "-" for missing, and the tree's paths
under lfs_mount.  `lfs overview` / `blfs overview` run it.  The init
mismatch warning is not printed before it (it says so itself).
`packagemanager info` keeps its meaning (package users).  README: the
command under "Names and places", and the BLFS-not-grafted note.

## 1.14.395 -- tar's relative paths are not directories at /

git's install, `(cd '/usr/lib/perl5/5.44/site_perl' && tar xof -)`, failed
with `./Git: Cannot mkdir: Permission denied` and
`./FromCPAN/Mail: Cannot mkdir: No such file or directory`; the repair
asked to "create /FromCPAN" -- missing_dirs_from_log matched from the slash
in "./FromCPAN".  An absolute path must now start a word (not after ".",
a letter, "~" or "-").  The real cause, site_perl not writable, is what
unwritable_dirs_from_log already resolves through the preceding cd.

## 1.14.394 -- a tool installed by the repair is on a LOGIN's PATH

git 2.56 (bootstrap stage 6) needs cargo, which its page does not list;
the repair installed rust, then stopped: "'cargo' is still not on PATH".
rust lives in /opt/rustc-<ver>, on PATH through /etc/profile.d/rustc.sh --
for the next login, not the running shell.  _install_missing_tool now asks
`env -i bash -lc "command -v <tool>"` and prepends that directory (not the
login's whole PATH: bash's default contains ".").  The retry builds via
`su -`, which reads profile.d anyway.

## 1.14.393 -- bootstrap stage 6: git

lfs-kernel's firmware is a git clone and a fresh system has no git.
`_bootstrap_finish` now installs git (--recursive: BLFS recommends curl,
which https clones need) after the certificates; state, status lines,
dry-run steps and "complete" all know six stages.  lfs-helper's closing
message and `lfs --help` mention it.  (1.14.392 already refuses an
lfs-kernel --run without git, before downloading.)

## 1.14.392 -- lfs-kernel in a chroot: the host's boot dir, and git first

The new tree inherits the host's kernel.conf, so `lfs-kernel --run` in the
chroot aimed at ESP=/boot/efi/EFI/NimGnu -- the host's boot directory on
the shared EFI partition -- and would have replaced the host's vmlinuz.  It
stopped only because git was missing, after a 150 MB download and config.
- In a chroot with --run: $ESP and /proc/1/root$ESP being the same
  directory (device:inode) with $KERNEL_NAME already in it refuses, and
  says to give this system its own ESP directory.
  LFS_KERNEL_SHARED_ESP_OK=1 overrides.
- No git while FIRMWARE_FROM=git or V4L2LOOPBACK=yes: refused up front with
  `packagemanager install git --run`.

## 1.14.391 -- the /etc/profile loop defaults to yes too

Asked.  `append a loop to /etc/profile so it reads /etc/profile.d/*.sh`
now [Y/n]: it only appends, keeps a backup, and without it nothing in
profile.d reaches a login.

## 1.14.390 -- creating a missing directory: Enter means yes

make-ca (bootstrap) installs update-pki.sh into /etc/cron.weekly, which a
fresh system does not have; the repair asked "create /etc/cron.weekly ...
[y/N]" and Enter declined it.  confirm_change takes a default as its second
argument; both directory-creation prompts pass `y` ([Y/n]).  The
/etc/profile edit keeps [y/N]; no terminal is still no.

## 1.14.389 -- bootstrap: "no BLFS book" in a fresh tree

`packagemanager bootstrap --run` after build-all: wheels fine, then
"wget: there is no BLFS book on this system".  install-tools picked the
first store whose books/ EXISTS -- blfs creates /usr/share/blfs/books on
every run -- so an empty one shadowed a book in ~/.cache/blfs, while
_blfs_book_on_host (which checks for html) said a book was there.
- install-tools: the first store that HOLDS an .html/.html.gz; copies the
  .meta too; and stages a second copy in $LFS/sources (blfs-book-<name>
  when the name lacks "blfs").
- bootstrap: before wget, with no book in the store, `blfs import`s a
  *blfs*.html from the sources dir (`_blfs_book_in_sources`).
Cause on the user's tree not confirmed (asked for the two listings).

## 1.14.388 -- build-all's last words: bootstrap first

`_say_what_is_yours_to_finish` listed the kernel first; lfs-kernel in a
fresh chroot cannot download (no wget, no CA certificates).  Now three
steps in order: `packagemanager bootstrap [--run]`, the kernel (ESP must
be this system's, mounted in the chroot), the bootloader.

## 1.14.387 -- lfs-kernel in a new system's chroot: the book's kernel

`lfs-kernel` in the chroot: "could not reach https://www.kernel.org/
releases.json" while ping worked.  No wget (BLFS) and no CA certificates
(make-ca, BLFS) yet.  Now: `_no_https_why` says which, `_sources_kernel`
takes the newest linux-*.tar.* in $SOURCES_DIR or /sources (the book's
chapter 10 kernel), and the build copies linux-$VERSION.tar.xz from there
before trying to download it.

## 1.14.386 -- lfs-sysvbook 1.0.2: `make --udev target`

Asked: build the new udev instead of patching the old one.  `--udev target`
keeps the donor's udev recipe and replaces every mention of its systemd
version (title, tarballs, man pages, docdir) with the target's, read from
the two headings ("Udev from Systemd-257.8", "Systemd-260.1"); the udev
section's files are then matched against donor+target URLs, so the
target's systemd tarballs stay in the wget-list.  Default stays `donor`.
Version swap tested on a synthetic section; no real book here.  The old
recipe's seds may not fit a newer systemd -- untested by any book.

## 1.14.385 -- udev (graft) vs 13.1's glibc: -Werror=override-init

13.1-sysv chapter 8 udev (the donor's systemd 257.x, transplanted) failed:
`errno-to-name.h:71:23: error: initialized field overwritten
[-Werror=override-init]` -- the old generator lets a new errno alias in
twice.  gen-chroot-scripts now starts udev/systemd build phases (when they
use meson) by turning -Werror=override-init into -Wno-override-init in
meson.build / ../meson.build.  Not built here.

## 1.14.384 -- lfs-sysvbook 1.0.1: the graft keeps .zip downloads

13.1-sysv chapter 8 SQLite: `python3 -m zipfile -e ../sqlite-doc-3530400.zip .`
-> FileNotFoundError.  The graft builds its wget-list/md5sums from chapter
3's links, and its regex took tar.*, tgz and patch only -- the doc zip was
never downloaded.  url_map_from_book, FILE_TOKEN and match_urls' stem now
take .zip (and .tbz2).  An existing graft has to be made again
(`lfs-sysvbook make ...`); or put the zip into $LFS/sources by hand.

## 1.14.383 -- the install phase runs serially

sed (chapter 8) failed its install with `/bin/sh: line 4: /usr/bin/sed:
Permission denied` and a good sed in place (p_sed 0755 afterwards):
install(1) writes the new file 0600 and chmods it last, and a parallel
recipe ran sed in that window.  lfs-phases `_pp_phase_install` now runs
install_pkg with every -j/--jobs removed from MAKEFLAGS and -j1 added
(PKGUSR_INSTALL_JOBS overrides).  Ninja and cmake --install ignore MAKEFLAGS.

## 1.14.382 -- GMP's pass count is a test step

13.1's GMP page counts passes with `cat $(find -name '*.log') | grep -c ^PASS`
(it used to awk a tee'd gmp-check-log, which the artifact rule caught).  Left
in the build phase without a test run, it counted 0 in config.log and
`grep -c` exits 1 on zero: build FAILED after a clean make, printing "0".
_TEST_DIAG_RE now also takes `find -name '*.log'` and `grep -c ^PASS/FAIL`;
binutils' `grep '^FAIL:' $(find -name '*.log')` moves to the tests with it.

## 1.14.381 -- chapter 7 read from the book (13.1 added Zlib, mpdecimal)

Fresh 13.1-sysv build: chapter 8's pkgconf (bundled meson-1.12.0, wrap.py
`import gzip`) died with No module named 'zlib'.  13.1 builds Zlib (7.10)
and mpdecimal (7.11) in chapter 7 before Python (7.12); CHROOT_STEPS_7 was a
fixed 12.x list, so Python 7.12 compiled without zlib.
- lfs `chroot_steps_7(secs)`: ch-tools-* package sections after 7.6, in
  book order, named <id suffix>-tmp; the fixed list (now with zlib-tmp,
  mpdecimal-tmp) is only the fallback.  gen-chroot-scripts and root_steps
  use it.
- lfs-helper `_py_stdlib_lib` / `_py_rebuild_cmd`: a missing module that is
  part of Python (zlib, _ssl, _ctypes, _bz2, ...) now says "rebuild Python"
  (python-tmp before chapter 8's Python, else Python), not "packagemanager
  install zlib" -- which does not exist inside the chroot build anyway.
A tree already past this: rebuild python-tmp (zlib from 8.6 is there now).

## 1.14.380 -- `lfs --help`: every command, and a new system start to finish

The epilog left out build-system restart, verify, show, fix-ownership,
manifests, version-check and the top-level search, script, sections.  All
listed now, plus a "a new system, start to finish" group (mkfs yourself,
set-book, session, run, build-all, bootstrap, lfs-kernel, restart).
README: "A new system" -- a new partition, and one that held a build.

## 1.14.379 -- `build-system restart` refuses with anything mounted inside $LFS

restart refused only the chroot's dev/proc/sys/run.  shutil.rmtree does not
stop at a mount: an ESP at $LFS/boot/efi or a bind mount would be emptied
too.  Every mount point below $LFS (from /proc/self/mounts) now stops it,
except $LFS/sources when the tarballs are kept.

## 1.14.378 -- a git entry installed by hand is not "installed"

vcam's binary was on PATH from a hand `make install`; p_vcam existed only
because `dev vcam` made it (no src, no install script).  The stack said
"already installed" and skipped it even with --only; `update vcam` found no
script, asked the book, and stopped at "NOT in the book".
- `_built_here(name)`: an install_* script in the package's home.
- stack: `_git_installed` = found (prog=/have=) AND built here; otherwise
  "to build", with a warning naming the hand-installed file it found.
- update: a name never built here that has a stack git entry is built from
  that entry (through _install_git_packages, reinstall=True), no book.
Untested here (no package users).

## 1.14.377 -- `dev` asked its readability question from root's cwd

`packagemanager dev` run from /home/n76310/Git/<project> reported every hub
source NOT READABLE.  `_dev_can_read` uses `su -s /bin/sh <acct>` (no `-`),
which keeps the caller's directory; the package account cannot enter it and
git fails on its own cwd before touching the repository.  `_dev_can_read`,
`_dev_trust` and dev --hub's as_owner now run with cwd="/".  Builds were
never affected (`su -` starts in the account's home).
diag.stack: the machine's own `git fastfetch` entry (ref 2.70.0), shipped.

## 1.14.376 -- `dev` names the clone a package was really built from

vcam was built from vision.stack's url= (git.christianimmanuel.de) before
`dev vcam` linked it to /srv/git.  Its clone's origin is the other URL, so
nothing matched the dev source and `dev` said "installed - (not built from
it yet)" while the stack said "installed".  Now: `installed <commit> (built
from <origin> -- not this source)` and `rebuild from this source:
packagemanager update vcam --run`.  Untested here (no package users).

## 1.14.375 -- the tree walk in parallel; libreoffice, openvpn, wireguard

"# scanning the tree for what this step touched" sat for a long time after
every step (fastfetch's failed install, here).  Three whole-tree walks end
each step: the file snapshot, the directory snapshot and the touched walk.

- lfs-helper `_pfind <top> <expr>`: the tree cut at the second level and
  fed to parallel finds (xargs -P nproc, max 16, 16 starts per find, one
  output file per find).  Same lines: a pruned start prunes (PF_NOSPLIT
  is never cut into), -xdev by hand (another filesystem is evaluated as
  itself, -maxdepth 0), cut levels evaluated as themselves.  Callers sort.
  `PM_SCAN_JOBS=1` is the old single find.  Used by snapshot,
  snapshot_dirs and the touched walk.
- The touched walk now prunes /root and /home like both snapshots do
  (never_adopt_list refuses them anyway).  It walked the desktop user's
  whole home after every step -- probably most of the wait.
- Tested here (2 cores, warm cache): old and new output byte-identical for
  all three walks on the sandbox's / (260k files).  The speed-up there is
  small; it needs cores and an NVMe.
- apps.stack `book libreoffice`.  avoid.stack keeps `avoid libreoffice`
  (harfbuzz recommends it), and a stack entry that NAMES an avoided package
  now builds it: the entry's own target is taken out of the --ignore list
  and the status count.  machine.conf [libreoffice]: bundled boost/nss/
  clucene/redland/odbc, no java/cups/ldap/postgresql/gpgmepp,
  --with-lang=de, and `__PREFIX__ = /usr`.
- packagemanager: configure_args reaches `./autogen.sh` when a script has
  no ./configure (libreoffice); flags are shlex-split, and the removal of
  the book's flag takes a quoted value whole (--with-lang='fr en-GB').
- machine.conf `__NAME__ = value` fills a book placeholder (<PREFIX> becomes
  __PREFIX__ in a script); one left unfilled is warned about at generation.
- network.stack: `book lzo`, `git libcap-ng` (v0.9.5, no BLFS page, no
  release tarball), `tar openvpn` 2.7.9 (GitHub release asset),
  `git wireguard-tools` v1.0.20260223.  Neither VPN is in BLFS.
- lfs-kernel enable: `tun` (TUN=y), `wireguard` (WIREGUARD=m); shipped
  kernel.conf carries both in CONFIG_SET.
- Not built here: libreoffice, openvpn, libcap-ng, wireguard-tools.

## 1.14.374 -- `pip install` inside a sed pattern (nmap)

Nmap-7.991 stopped before building: `sed: -e expression #2, char 48:
Invalid preceding regular expression`.  The page patches its Makefile.in
with `sed -ri ... -e '/pip install/s#(ZENMAP|NDIFF)DIR\)/#&dist/*.whl#'`,
and render_script's _pip_reinstall appended
`${PM_REINSTALL:+--force-reinstall}` after EVERY `pip3? install` -- inside
that pattern too, where `${` is invalid ERE.

- _pip_reinstall only rewrites `pip install` in command position: line
  start or after && ; | ( then do, optionally `sudo` / `python3 -m`.
  Tested: nmap's three sed lines unchanged and running correctly on a
  sample Makefile.in; pip3 / make && pip3 / python3 -m pip / then pip /
  sudo pip3 still get the flag; a quoted mention does not.
- The failed attempt left the old script in p_nmap's home:
  `install nmap --run --regenerate`.

## 1.14.373 -- ncat

- network.stack: `book nmap` after openssh, expect `command -v ncat`.  ncat
  only exists as part of nmap's page (BLFS ch. 16, Nmap-7.993 in svn:
  ncat, ndiff, nmap, nping, zenmap).  Recommended deps (libpcap,
  liblinear, libssh2, Lua, PyGObject) are left to the plan -- without them
  nmap builds bundled, older copies.  vcam-ctl needs ncat.

## 1.14.372 -- vcam + onnxruntime, `dev -h` is the recipe, KERNEL_NAME=vmlinuz

- kernel.conf ships KERNEL_NAME=vmlinuz (builds become the boot default;
  the previous stays as vmlinuz_old).
- vision.stack: `tar onnxruntime` (Microsoft's prebuilt CPU release
  v1.31.1, onnxruntime-linux-x64-<ver>.tgz -> /opt/onnxruntime, build=true)
  and `git vcam` (git.christianimmanuel.de/linux-system/webcam-loopback-
  manipulation-screensharing-and-stuff.git): make OPENCV=1 ORT=1
  ORT_HOME=/opt/onnxruntime PREFIX=/usr, same variables on install.  vcam's
  Makefile defaults ORT_HOME to the BUILDER's ~/.local/share/vcam and sets
  an rpath to it -- for a package user that would tie the binary to its
  home.  Read from INSTALL.md and the Makefile; asset name by upstream's
  convention (the release page did not list assets); not built here.
- `packagemanager dev -h` (epilog) and a bare `dev` with nothing set up
  print _DEV_HOWTO: stack entry -> dev --hub -> first build, then commit +
  push local + update.
- update for tar entries: a v-prefixed tag with a bare-version file name
  (v1.31.1 / ...-1.31.1.tgz) now moves both, in the build and in the pin.
- _github_latest_tag fallback keeps only version-like tags (onnxruntime has
  `test-tag`, which sorted above every digit).  The redirect itself answers
  403 from the sandbox now; on the machine it is the primary path.

## 1.14.371 -- `submodules=no` for git entries

The first sdl3-mixer clone pulled eleven submodules (flac, fluidsynth,
libgme, libxmp, mpg123, ogg, opus, opusfile, tremor, vorbis, wavpack).
They are SDL_mixer's copies for platforms without those libraries
(SDLMIXER_VENDORED is ON only on Android/MSVC); here they are cloned and
never built.

- Stack option `submodules=no` -> the generated script carries
  git_submodules="0" (on its own line after git_ref=); lfs-phases then
  clones without --recurse-submodules and skips both `submodule update
  --init --recursive` calls.  Default unchanged (wl-mirror's protocols ARE
  its submodules).
- sway.stack: submodules=no on sdl3-image, sdl3-ttf, sdl3-mixer (all three
  ship external/ copies; vendoring is off on Linux).
- Tested: generated scripts (wl-mirror without the line, sdl3-mixer with
  it; both pass bash -n); a repo with one submodule cloned with the
  lfs-phases lines -- default clones it, git_submodules=0 does not.
- An existing clone keeps what it already downloaded.

## 1.14.370 -- SDL3_mixer

- sway.stack: `git sdl3-mixer` (libsdl-org/SDL_mixer, ref=release-3.2.4 --
  GitHub's latest release, read via the /releases/latest redirect), after
  sdl3-image and sdl3-ttf.  CMake with tests and examples off.  Read from
  the release's CMakeLists: built-in WAV/AIFF/VOC/AU, dr_flac, dr_mp3,
  stb_vorbis, timidity; libFLAC/mpg123/vorbisfile/opusfile/xmp/gme/
  fluidsynth/wavpack are optional and, without SDLMIXER_STRICT, a missing
  one is a status message, not an error.  Not built here.
- Noticed: SDL_image's latest release is 3.4.8; the stack pins 3.2.4.

## 1.14.369 -- fcron reinstall, run-parts, and `lfs-kernel promote`

**fcron.**  Reinstall failed: `install: cannot remove '/usr/bin/fcrontab':
Operation not permitted` -- fcrontab is root 6755 after the first install,
and the lease hands a root setid file only to the package setid.conf names.
fcron had no line.  The page's run-parts (and the cron.* folders the
system table calls) had never been installed, and the systemd book does not
pass --with-systemdsystemunitdir=no.

- setid.conf: fcrontab 6755 root:fcron (what the machine has), fcrondyn and
  fcronsighup with mode `-` = "the mode it had before the phase": the lease
  ledger records it, lease_settle uses it.  packagemanager's hand-back skips
  chmod for `-`; shadow-pam.sh skips `-` lines.
- shadow-pam.sh read FOUR columns since the package column arrived
  (1.14.310): group was "-|shadow", every chown asked for that group and
  failed (a warning only).  Reads five now.
- configure_args merge: compared flags as name=value, so
  --with-systemdsystemunitdir=no looked for an opposite that no page writes,
  and a book value for the same flag stayed -- after ours, so it won.  Now by
  name: the opposite form AND the same flag with any value are removed
  before ours goes in.  Tested both ways.
- package-fixes.conf [fcron] configure_args = --with-systemdsystemunitdir=no.
- services.stack: `cfg fcron-periodic` after fcron (stacks/fcron-periodic.sh):
  /usr/bin/run-parts exactly as the page writes it (replaced if it differs),
  /etc/cron.{hourly,daily,weekly,monthly} 754 if missing, systab.orig with
  the page's four lines ONLY if there is none (an existing one is the
  user's; it says whether it calls run-parts).  expect= run-parts + weekly.
  Tested in a scratch root: first run writes, second changes nothing,
  run-parts runs a job and skips its .bak.

**lfs-kernel promote [ver|file] [--run].**  With KERNEL_NAME=vmlinuz_new a
build never becomes the boot default; the ESP had collected vmlinuz.back,
vmlinuz_new_old and friends from doing it by hand.
- Reads each image's release from the bzImage header (offset 0x20E, as
  file(1) does), refuses without /lib/modules/<release>, keeps vmlinuz as
  vmlinuz_old, writes vmlinuz (via .tmp + mv, compared after) and
  vmlinuz-<release> for verify.  Says how to set KERNEL_NAME=vmlinuz and
  names leftover empty-version files.  Dry run without --run.  Skips the
  version lookup, account creation and src dir like the other reports.
- Install: the version comes from the built tree
  (include/config/kernel.release); an empty one refuses instead of writing
  vmlinuz-, config-, System.map-.
- Tested on a scratch ESP with fake bzImages: dry run, run (7.2.11 ->
  vmlinuz, 7.2.6 -> vmlinuz_old), rerun = nothing to do, missing modules
  refused.

## 1.14.368 -- evtest

- diag.stack: `git evtest` (gitlab.freedesktop.org/libevdev/evtest,
  ref=evtest-1.35), after usbutils/pciutils.  autotools: autogen.sh runs
  configure with --prefix=/usr; no library dependencies; the man page only
  when asciidoc + xmlto exist.  freedesktop's GitLab refuses automated
  reads from the sandbox, so the tag is from knowledge, not checked here:
  `packagemanager stack diag --check-refs` confirms it on the machine.

## 1.14.367 -- `update` for stack tarball entries (yt-dlp)

`update --run --yes yt-dlp`: "looking up yt-dlp in the book", then "1 not
in the BLFS book at all" and nothing.  yt-dlp is a `tar` entry of
media.stack (a pinned GitHub release tarball); update knew book pages and
git clones only.

- _update_tar_packages(), first thing in cmd_update after --stack
  expansion: for each named package whose stack entry is `tar`, a GitHub
  release URL (github.com/O/R/releases/download/TAG/...) is compared with
  _github_latest_tag() -- the /releases/latest redirect read without
  following it (pre-releases excluded); offline fallback: newest
  non-rc/beta/nightly tag from ls-remote.  Same tag: "is the latest
  release".  Newer: the entry with TAG replaced in every option (url, pkg)
  is generated and built via install_local("update"); after success the
  pin moves in the stack file (only the entry's own lines, .bak kept).
  Non-GitHub tarballs: says where the pin is and the --only command.
- _stack_git_entry(name, with_file=True) returns (entry, stack file).
- Tested: copy of media.stack + avoid.stack, mocked latest 2026.10.05 --
  dry run text; run builds .../2026.10.05/yt-dlp.tar.gz and
  pkg=yt-dlp-2026.10.05.tar.gz, verb update, stack diff = the two lines.
  The real lookup from the sandbox returned 2026.08.19 (= the pin).

## 1.14.366 -- wl-mirror

- sway.stack: `git wl-mirror` (github.com/Ferdi265/wl-mirror, ref=v0.18.5,
  the latest release), after slurp.  CMake; wayland-protocols and
  wlr-protocols are git submodules (proto/ uses them when their .git
  exists), and lfs-phases clones with --recurse-submodules.  Requires
  wayland-client/-egl, egl, glesv2 (mesa); WITH_GBM=ON adds gbm + libdrm
  (needs=mesa,libdrm); INSTALL_DOCUMENTATION=ON uses scdoc, which is an
  earlier entry of the same stack.  INSTALL_EXAMPLE_SCRIPTS off: wl-present
  needs pipectl, which no stack builds.
- Read from the project's CMakeLists (top, deps/, proto/); not built here.

## 1.14.365 -- the shipped backup.conf and kernel.conf follow the machine

The user's installed copies were ahead of the shipped ones (make install
had left both as .new):

- backup.conf: `/usr/share/vim/vim92/colors/restored.vim` in [system:vim];
  [system:accounts] commented out (a new system gets its accounts from its
  own build; old passwd lines bring back uids the new tree does not use).
  lfs-backup cuts every line at `#`, so the block is simply skipped.
- kernel.conf: CONFIG_SET gains BTRFS_FS=y, built in -- the new system's
  root is btrfs and nothing loads modules before / is mounted.

## 1.14.364 -- Errno 99 is IPv6; get-sources crashed on its own counter

Second get-sources run: all 35 GNU/savannah files failed every try with
`[Errno 99] Cannot assign requested address` (twice `timed out`), then
`TypeError: 'int' object is not callable`.

- The crash: cmd_bs_get_sources counted failures in a local `fail`, which
  shadowed fail() -- the md5 step called the int.  Counter is `nfail` now.
  With files missing, the md5 check is skipped and the message says MISSING
  (it blamed "a mirror returning an error page" for files that were absent).
- Errno 99 (EADDRNOTAVAIL) on connect: an IPv6 address the machine cannot
  send from.  Python's create_connection reports the FIRST error, hiding
  what IPv4 did.  _fetch_first now switches the process to IPv4
  (_force_ipv4 wraps socket.getaddrinfo) on EADDRNOTAVAIL/ENETUNREACH,
  says so once, and retries the same URL uncounted.
- _alt_urls: ftp.gnu.org/gnu/X -> ftpmirror.gnu.org/X (GNU's redirector);
  download.savannah.(non)gnu.org/releases -> download-mirror.savannah.gnu.org.
- Last resort, after every source failed in Python: the host's wget
  (`--tries=3 --timeout=30`, into .part, renamed on success).
- Tested with mocks: alt URL mapping; Errno 99 -> IPv4 -> success, and
  getaddrinfo returns only AF_INET afterwards; all-Python-fail -> wget tried
  in order, mirror succeeds.  Not tested against the user's network.

## 1.14.363 -- get-sources retries; ~lfs/.bashrc gets the configured triplet

New build (13.1-sysv on nvme0n1p9): get-sources failed half the GNU
tarballs with `<urlopen error [Errno 99] Cannot assign requested address>`
while other files from the same hosts came through.

- _fetch_first(sources, dest): per source up to 3 tries, pausing 3s/8s on a
  network error; an HTTPError (404 = this mirror does not have it) is final
  for that source and the next is asked at once.  After the loop, one more
  round for what still failed (after 20s), then the names that are still
  missing and the command to resume (existing files are skipped).
- 4.4: ~lfs/.bashrc was the book's text: LFS_TGT=$(uname -m)-lfs-linux-gnu
  and MAKEFLAGS=-j$(nproc), on a tree configured for x86_64-nimgnu-linux-gnu
  and -j14.  The build never reads it (run_as_lfs embeds the variables, the
  chroot reads config/env), but a `su - lfs` by hand would cross-compile for
  the wrong target.  Both lines now carry the configured values.
- Tested: mocked fetch -- mirror 404 asked once, upstream Errno 99 twice
  then success; all-fail returns the error; the .bashrc substitution.

## 1.14.362 -- remove found no files by package name; gitsync is `make install`

- `remove [--purge] <name>` passed the name AS TYPED to the file search and
  the delete (`su - gitsync`, `forall_direntries_from gitsync`).  No such
  account, so _can_su said no, the search ran as root for a user that does
  not exist and found nothing: "uninstalled 0 files owned by gitsync", then
  --purge deleted the account and home -- on an installed package that
  orphans every file it installed.  remove_one now resolves pkgusr_name()
  once and uses the account for groups, search, delete and the report.
  (Earlier the userdel itself had been fixed the same way; the search was
  not.)  Tested with mocks: groups/scan/remove all receive p_gitsync.
- --purge also deletes lfs-helper's phase record (progress/phases/<name>
  and /<account>): the rebuild after a purge said "keeping the source tree:
  'build' already finished here" about a deleted tree.
- gitsync: the served repository is flat (user's ls: apache cron gitsync
  gitsync.conf Makefile README.md web); install="make PREFIX=/usr install".

## 1.14.361 -- gitsync's real layout; one door for new accounts

- The cloned Git-Server repository (1d84f22) has `gitsync` as a FILE at the
  top level, so `make -C gitsync` stopped: "gitsync: Not a directory".  The
  web view had shown a gitsync/ folder.  The entry's install now takes
  whichever layout is there (`if [ -d gitsync ]; then make -C gitsync ...;
  else make ...; fi`).  Tested on both layouts with DESTDIR.
- install --local / stack git entries created a missing account with a bare
  add_package_user call, skipping create_package_user (fix-home + home
  init), so pm-install opened with "misplaced home: p_gitsync is recorded at
  /usr/src/p_gitsync" for a brand-new account.  It now calls
  create_package_user.

## 1.14.360 -- a useradd over two lines

rsync (pulled in by gitsync) failed in install:
`*** useradd: 'rsyncd' does not exist and a package user cannot create it`.

- create_service_accounts_from_script read the script line by line.
  rsync's page continues its useradd with a backslash, so the account name
  (the last argument) came out as the backslash: the group was created, the
  user never was, and the package user's own useradd hit the wrapper.
- _join_continued_lines() joins backslash-continued lines before the
  groupadd/useradd lines are picked out.
- Tested: rsync's two-line useradd -> name rsyncd, full command; fcron's
  one-line form unchanged.
- Noticed, not changed: rsync's generated build_pkg is empty and
  configure/make sit in install_pkg (they follow the root-only account
  block on the page).  It builds either way.

## 1.14.359 -- gitsync

- sway.stack: `git gitsync` from the Git-Server repository
  (https://git.christianimmanuel.de/web-tools/Git-Server.git -- the server
  says repos clone as <category>/<name>.git; not reachable from the
  sandbox, so unverified).  A bash script: build="true", install="make -C
  gitsync PREFIX=/usr install" (the root Makefile installs a `gitsync` FILE
  where the root has a directory; gitsync/Makefile is the real one).
  needs=rsync,openssh: rsync was in no stack.
- Meant to be a dev package like swas: `dev gitsync --hub
  ~/Git/Git-Server --run` after the first build.

## 1.14.358 -- untracked files in the package's clone

`update browser`: the tracked edits were saved and reset (1.14.355), then
`error: The following untracked working tree files would be overwritten by
checkout: HANDOVER.md` -- a hand-made file in p_browser's clone, which a
new commit now tracks.

- lfs-phases: untracked, NOT ignored files in a git package's clone are
  tarred to `$HOME/<name>-untracked-<date>.tar`, then `git clean -fd`.
  Ignored files (the project's build output) stay.  If the tar fails,
  nothing is removed and the phase fails saying so.
- Tested: clone with hand-made HANDOVER.md + ignored build/x.o; upstream
  adds a tracked HANDOVER.md -- tar holds it, checkout succeeds, x.o stays.

## 1.14.357 -- minibrowser is browser; `packagemanager rename`

The browser's entry was `minibrowser`, kept only because p_minibrowser
existed (the program is Browser: browser-mini, browser-big).

- sway.stack: `git browser ...` (stack-version 1.14.357).  sway-session.sh's
  skeleton binds Mod4+b to `browser-mini` -- `exec minibrowser` named no
  program at all.  Regression tests now expect the entry `browser`.
- `packagemanager rename <old> <new> [--run]`: refuses while the account
  has processes; usermod -l -d -m (uid kept, so every file keeps its
  owner), groupmod -n; in the home: install_<old>* renamed and only their
  name/name_version/pkg/### header lines rewritten, src/<old>-* renamed,
  VERSION's leading name; every installed stack entry `<kind> <old>`
  (with .bak); the stacks' .done records; the dev-sources line.
- Tested: throwaway p_minibrowser with script, VERSION, clone dir, stack,
  done-record and dev source -- all renamed; a command line mentioning the
  old word untouched.

## 1.14.356 -- dev --hub, and a status that says which copy is newest

The user's checkout and p_swas's clone differed (`/* test` in one), and
there was no way to see why short of diffing files.

- `packagemanager dev <pkg> --hub <checkout> --run`: as the checkout's
  owner, `git clone --bare` into /srv/git/<name>.git (DEV_HUB, created
  owner-owned 755; core.sharedRepository=0644 + a+rX so package users can
  read whatever the owner's umask), adds/re-points remote `local` in the
  checkout, registers the bare repo as the source, trusts it for the
  account, and removes the account's ACLs from a previous source under
  /home.  The home stays closed.  Release = `git push local <branch>`.
- dev-sources.conf lines may carry `<- <checkout>`; lfs-phases' awk strips
  it.  _dev_entries() returns (source, checkout).
- `packagemanager dev` lists per project: source + followed ref, installed
  commit (the package clone's HEAD), source commit ("<- newer: update"),
  and the checkout's branch/commit with unpushed commits and uncommitted
  files.
- _git() and _git_clone_dir read with --git-dir/--work-tree instead of
  -C.  Root reading a repository another account owns with -C is refused
  ("dubious ownership"), so _git returned "" for every package clone --
  `update swas` printed `main moved ? -> 0ec52012`.
- Tested with two real accounts (dev owner, package account; checkout under
  a 700 directory): hub creation; package account clones from the hub with
  no access to the checkout; status shows pushed = installed, then 1
  unpushed + 1 uncommitted, then "newer" after a push; migrating a home-ACL
  source to --hub removes the ACLs from the parents and the tree.

## 1.14.355 -- the package's clone is a build tree

First `update swas` from a dev source: fetch fine (9f42169..0ec5201), then
`error: Your local changes ... would be overwritten by checkout` for
Makefile, README.md, config.example, swas.c in p_swas's clone -- hand edits
from before there was a checkout to work in.

- lfs-phases: tracked uncommitted changes in a git package's clone are
  saved to `$HOME/<name>-local-changes-<date>.patch` (the package's home),
  then `reset --hard`.  If the patch cannot be written, nothing is reset
  and the phase fails saying so.  Untracked files (build output) stay.
- Tested: fragment on a clone with an edited tracked file and a build
  product -- patch holds the edit, checkout of the moved branch succeeds,
  build.o untouched.

## 1.14.354 -- dev sources: build your own programs from your checkout

swas, swbr, swov and the browser are developed on this machine.  Their git
entries cloned the server, so a change had to be pushed before the system
could have it, and the clone in p_swas's home is the package's, not a
place to work.

- `/etc/pkgusr/dev-sources.conf`: `<account> <checkout>` per line.
  `packagemanager dev <pkg> <path> --run` writes it, grants the account
  read access with ACLs (x on non-world-x parents, rX on the tree, the same
  as default ACL for later files), names the checkout in the ACCOUNT'S git
  config, and verifies by running ls-remote as the account.  `dev` lists
  with an access check; `--off --run` removes.  `~/` means main_user's home.
- lfs-phases: a dev source replaces link=; an existing clone whose origin
  differs is re-pointed (set-url) either way; local clones use --no-local.
- packagemanager: _git_pkg_state uses the dev source, so `update` sees
  local commits; _ls_remote reads a local repository with
  `git --git-dir=<.git> for-each-ref` (root, no ownership refusal).
- WHAT GIT REQUIRES, tested with 2.43: a repository owned by someone else
  is refused ("detected dubious ownership").  `-c safe.directory=*` does
  NOT help for clone/fetch/ls-remote -- git clears command-line config
  before the process that reads the other repository.  The entry must be
  in the reading account's global config and must be the .git path (the
  work-tree path alone is refused).  An explicit --git-dir read is allowed.
- Only committed work on the followed branch is installed.
- Tested: second account, private (700) parent, umask-077 repo: refused
  before, readable after the grant; clone, then fetch of a new commit and a
  new branch made AFTER the grant (default ACL).

## 1.14.353 -- ldconfig by absolute path (ntfs-3g)

ntfs-3g 2026.7.7 built and installed everything, then failed in
src/install-exec-hook:
`/sbin/ldconfig: Renaming of /etc/ld.so.cache~ to /etc/ld.so.cache failed:
Operation not permitted`.

- The ldconfig wrapper only works for packages that find ldconfig on PATH.
  ntfs-3g's configure searches /sbin first and bakes LDCONFIG=/sbin/ldconfig
  into its Makefile.
- lfs-helper auto-repair `_ldconfig_from_log`: on that error, the retry
  gets LDCONFIG=<wrapper> plus MAKEFLAGS='<current -jN> LDCONFIG=<wrapper>'.
  A variable in MAKEFLAGS counts as a command-line definition, so it beats
  the Makefile's assignment, in sub-makes too.  Once per build.  Root still
  refreshes the cache after the install.
- Tested: the function's output (keeps the effective -j), and GNU make
  honouring MAKEFLAGS LDCONFIG= over `LDCONFIG = /sbin/ldconfig` at top
  level and in a sub-make.

## 1.14.352 -- ntfs-3g

- services.stack: `book ntfs-3g` after exfatprogs.  The kernel's ntfs3
  mounts NTFS; ntfs-3g adds mkntfs / ntfsfix / ntfsresize / ntfslabel
  (what gparted calls for NTFS) and mount.ntfs-3g.  The book builds it with
  its bundled FUSE, so the only other need is FUSE_FS in the kernel.
- lfs-kernel: `enable fuse` (FUSE_FS=m).  kernel.conf ships it in
  CONFIG_SET.
- Not run: the book page itself (no book in the sandbox); the entry parses.

## 1.14.351 -- which version, which book, and `packagemanager books`

`stack media` printed `book webkitgtk  book WebKitGTK-2.54.0` for a
package that IS 2.54.0: "book X" read as "will build X", and nothing said
which book X came from.  `blfs books` listed four svn tarballs and a 13.0
book as "? version ?", with no way to tell whether anything used them.

- Stack rows are columns now: entry, installed, book, from, verdict
  (current / update available / not installed / newer than this book).
  Under the table: the books the stack reads, and one line each for
  `stack --run` (not installed) and `update --stack --run` (behind), with
  the names.  _stack_row_view() does the judging; the run logic still uses
  the old states.
- `packagemanager books`: every cached LFS and BLFS book with who reads it
  -- lfs default / build book, the BLFS default, each stack's from-book
  (with its entry count), each machine.conf / package-fixes.conf `book =`.
  The newest svn tarball is "source of the svn book"; older ones, and books
  nothing names, are "not used".  `--prune --run` removes those (+ .meta
  + blfs's parsed index of them).  Selectors are resolved with
  `blfs path --offline`: listing books never touches the network.
- blfs: after stitching a new svn tarball, the older dated tarballs are
  deleted (keep the newest -- the next refresh compares its name).
  `blfs books` labels files without .meta from their name and mtime
  instead of "?".  blfs was missing `import glob` for that -- pyflakes
  caught it before release.
- Tested: fake store (both tools' layouts) -- listing, then prune removes
  12.3 LFS, 13.0-systemd and the old svn tarball, keeps the rest; stack rows
  rendered with mocked versions.

## 1.14.350 -- --clean after `update` ran as the wrong account

`update --stack media` installed WebKitGTK 2.54.0; its --clean then kept
five libraries and undid itself:
`!! no unpacked source in /root`.

- `update` passes the BOOK name (`webkitgtk`) to _clean_after_install.
  getpwnam("webkitgtk") fails, so:
  - the reapply could not su and ran `sh -c "cd ~ && ..."` as root, in
    /root, where no source is;
  - own_uid was None, which silently turned off "only files this package
    still owns" and "its own files are not users of its libraries" (hence
    "1 file in p_webkitgtk still links against libjavascriptcoregtk-4.1").
  _clean_after_install, _orphan_sweep and _reapply_install now resolve
  pkgusr_name() first (idempotent, so the callers that already passed the
  account are unaffected).
- Old libraries kept "because p_minibrowser links against
  libjavascriptcoregtk-6.0.so.1" -- but that soname now points at the new
  file.  A library whose soname symlink resolves to a different, current
  file is not needed by anyone; only a soname that would vanish asks
  _needed_by.
- Tested: temp lib dir -- libjsc.so.1.6.10 behind a soname served by
  1.8.0 is a victim; libgone.so.0.10.13 whose soname would vanish, with a
  user, is kept.

## 1.14.349 -- compare a script with the book it came from

After 1.14.348, script-status still said "edited" for the five
machine.conf-only media scripts.

- The machine.conf check compared the script with the book the package
  reads NOW.  media reads svn (gst 1.28.7, WebKitGTK 2.54.0, SysV wording);
  the scripts on disk are 1.28.6 / 2.52.5 from the default book.  Different
  page, different text: that comparison can never match.
- classify_script now also finds a cached book that has the script's OWN
  version (default book, the package's book, /usr/share/blfs/books/*),
  generates that page and compares with machine.conf applied.  Only-
  machine.conf -> state `machine.conf`, safe to --regenerate.
- The comparison's merge runs quietly: no more "machine.conf [x]: ..."
  lines in script-status output.
- For scripts still marked edited, the summary also prints the
  `update ... --regenerate --run` command, for when you know you never
  edited them.
- Still conservative: if blfs itself generated that page differently since
  (a newer script format), the script still reads "edited".
- Tested: mocked books -- machine.conf-only -> machine.conf; one extra
  hand-written line -> edited.

## 1.14.348 -- 1.14.347 deleted half of packagemanager

`packagemanager script-status ...` on 1.14.347: `NameError: name 'cmd_info'
is not defined`.  Every command failed the same way -- argparse is built
before any command runs.

- Cause: the 1.14.347 script-status summary edit replaced a block found with
  `s.index()`.  That block (`_act` / "nothing needs attention") existed
  TWICE -- once in `verify`, once in `script-status` -- and the search hit
  verify's first.  Old-start-to-new-end swallowed everything between them:
  about 8,500 lines, including cmd_info, the network command, git installs,
  the per-stack book plan and the pruned pkg.lst scan.
- py_compile passed, because what was left was valid Python.  A NameError at
  argparse time is not a syntax error.
- Rebuilt from the 1.14.320 upload for the lost span, then every change of
  1.14.321..347 in that span re-applied with replacements that assert the
  old text occurs exactly once.  The network command was re-written from its
  1.14.342 draft plus the 343/344 checks (per-runlevel links, WPA_SERVICE
  hand-off, DHCP_START -b, /sbin paths).
- Check now part of every release: `pyflakes` on a copy, no undefined names
  except STACK_DIR (set through globals()); every `def` of the last good
  upload still present.  Here: 0 missing, 15,926 lines.
- Tested: --help, `network`, `script-status` in the sandbox.  Not run: the
  regression suite.

## 1.14.347 -- the tool's own edit is not yours

`script-status` on the media stack: five "edited", three "outdated" -- and
the five were exactly the five with a machine.conf section (gstreamer10
gst_debug, plugins-base alsa, plugins-bad webrtc..., plugins-ugly gpl,
webkitgtk's cmake switches).  The user had edited none of them.

- A generated script carries `### pm_md5=` of what the BOOK produced.
  apply_machine_opts merged machine.conf in AFTERWARDS, so the checksum
  stopped matching and the merge read as a hand edit -- with advice to
  hand-merge edits nobody made.
- Going forward: apply_machine_opts re-stamps the checksum after its merge,
  but ONLY for a script that was pristine before it.  One the person really
  edited keeps its old checksum, so a later migration still stops and asks.
  (_restamp_md5 touches the checksum only, never the format stamp.)
- Scripts already on disk: a new state, `machine.conf`.  classify_script
  builds what this machine would get -- the book's script with machine.conf
  applied -- and compares it with the version number and tarball checksums
  normalised away.  If that is the whole difference, nobody touched it.
  Conservative: a page whose commands changed between versions still reads
  as edited.  migrate-scripts treats it like "outdated" (no hand-merge).
- The summary said "nothing needs attention" directly under five "edited"
  lines.  It was copied from `verify` and tested for "not installed" /
  "broken", which a script never is.  It now says which scripts carry edits
  (merge) and which do not (safe to --regenerate, with the command).
- Tested: a script differing only by `-Dwebrtc=enabled` and the version is
  "machine.conf"; the same with one extra hand-edited command is "edited".

## 1.14.346 -- the replay command dropped --regenerate

First real run of `update --stack media` against svn: the plan was right
(webkitgtk 2.52.5 -> 2.54.0, gstreamer 1.28.6 -> 1.28.7, libvpx 1.16 ->
1.17, each "read from svn-combined-nochunks.html"), and three things around
it were not:

- "Dry run -- this exact command runs THIS plan" printed the stack EXPANDED
  into nineteen names and WITHOUT --regenerate, after a dry run that had
  --regenerate.  The command offered as exact would have brought the
  old-format-script warning straight back.  It now prints `--stack <name>`
  when a stack was asked for, and carries --regenerate, --recursive,
  --test and --keep-sources.
- "Checking 19 package(s) against the book (13.1-systemd)" was false for
  the 11 that read svn.  It now says "(13.1-systemd); 11 from
  svn-combined-nochunks.html".
- "other ways to choose: ... update --stack media" was offered to someone
  running `update --stack media`.  Not any more.

## 1.14.345 -- the svn book is the SysV edition, and it is alive

Checked against the site on 2026-09-24:

    /blfs/view/svn/      System V Edition   r13.1-245   2026-09-23   WebKitGTK-2.54.0
    /blfs/view/systemd/  systemd Edition    r13.1-212   2026-09-19

- `from-book svn` in media.stack (1.14.321) was written with "check the
  selector" as an open question.  It is the right selector -- and a better
  one than I knew: the development book is the SysV edition, so every page
  media.stack reads from it has SysV commands and no systemctl to shim.
- The "BLFS stopped publishing a SysV edition after 12.4" statements (this
  file's header, two comments in blfs) are corrected: there was no SysV
  13.0, but the development book is SysV and current.  The LFS side
  (lfs-sysvbook grafting) is untouched -- that is about the LFS book, which
  was not checked here.

## 1.14.344 -- the hand-off is optional, and without it there is no address

Read against the real blfs-bootscripts-20250225 (the user sent the tarball):

    services/wpa:    CFGFILE=/etc/sysconfig/wpa_supplicant-${IFCONFIG##*.}.conf
                     ... if [ -n "${WPA_SERVICE}" ]; then
                         IFCONFIG=${IFCONFIG} /lib/services/${WPA_SERVICE} $1 up
    services/dhcpcd: /sbin/dhcpcd $DHCP_START $1

- The config file is named after the IFCONFIG FILE's suffix, not after
  $IFACE -- so ifconfig.wlan0 reads wpa_supplicant-wlan0.conf even if
  IFACE= says something else.
- WPA_SERVICE is what starts dhcpcd, and it is OPTIONAL: a file that says
  SERVICE="wpa" and nothing more associates and never asks for an address.
  No FAIL line, because nothing failed.  `packagemanager network` and
  `cfg net-wifi` both report it now, with the two lines to add.
- DHCP_START without -b is reported (network) for any file that reaches
  dhcpcd, directly or through wpa.
- Both services hard-code /sbin/dhcpcd and /sbin/wpa_supplicant; the report
  checks those exact paths, not PATH.
- The report prints the chain per wpa interface:
      wlan0  SERVICE=wpa  WPA_SERVICE=dhcpcd  DHCP_START=-b -m 100
- There is nothing more to install for dhcpcd: blfs-bootscripts ships the
  two service scripts and no init script, and both are in place.

## 1.14.343 -- two network links in one runlevel

The first `network` report on the machine showed

    boot : S10network, S20network

which the command printed as a flat list, so it read like one fact.  It is
two: if both are in the SAME runlevel the network script runs TWICE at
boot -- every interface brought up twice, a second dhcpcd started for each
-- and that reads like a flaky boot rather than a leftover link.  Links are
now printed as rc<N>.d/S<NN>name, the default runlevel is named, and two
links in one runlevel is a "thing to look at".

## 1.14.342 -- one command for "why is there no address after a reboot"

`packagemanager network`, read-only:

  * every interface: state, address, its ifconfig.<iface> file (or none),
    whether ONBOOT is yes and which SERVICE it names
  * the default route, the dhcpcd processes (and whether one is a
    [manager]), the wpa_supplicant processes
  * where the INSTALLED wpa service looks for its config (read out of
    /lib/services/wpa, as net-wifi does since 1.14.333) and whether the file
    is there for each interface that asks for it
  * whether the `network` script is linked into any runlevel -- if it is
    not, nothing reads any of those files at boot
  * a "things to look at" list: a file for an interface that is not here, an
    interface that is up with nothing bringing it up, one that is up with no
    address, a missing wpa config

  It also states the thing that keeps being rediscovered: dhcpcd has no init
  script.  BLFS ships none (`blfs/init.d/dhcpd` is the SERVER), so
  /lib/services/dhcpcd runs only from ifup -- "enable dhcpcd at boot" is not
  a thing that exists, and bootscripts.sh has known this since 1.14.x.

## 1.14.341 -- a tool the book's commands never name

    checking for itstool... no
    configure: error: itstool not found

gparted's script says `./configure`; the word "itstool" is nowhere in it,
so the prereq check -- which reads the script -- could not know, and the
stack stopped one package short with the answer on the screen.

- `packagemanager provider <program>` is new: it answers from _BUILD_TOOLS
  plus the book (itstool -> itstool, xsltproc -> libxslt, cargo -> rust).
  The knowledge was already here; nothing outside could ask for it.
- lfs-helper's repair loop reads a missing tool out of the log --
  `configure: error: X not found`, `configure: error: cannot find X`,
  meson's `Program X not found`, `X: command not found` -- asks for its
  provider, installs THAT, and runs the phase again.  Only when the tool is
  really absent from PATH, and only one level deep (PM_IN_TOOL_REPAIR): a
  repair that can start a repair that can start a repair is a fork bomb
  with good intentions.
- When no page provides it, the box says so and stops, rather than
  pretending a retry would help.
- Tested: five wordings extracted correctly (itstool, cannot-find, meson's
  Program, command-not-found, and a name no page provides).

## 1.14.340 -- a man page with colons in its name

XML::Parser: six repair rounds, all of them granting directories, and the
install still failed.  The report said

    /usr/share/man/man3/XML   missing; parent /usr/share/man/man3 is drwxrwxr-t

-- a file that has never existed.  The real name is
`/usr/share/man/man3/XML::Parser.3`, and both path extractors cut it at the
first colon: their character class was `[A-Za-z0-9._/+-]`.  So every Perl
man page has been reported under a truncated name, and the file that
actually blocked the install was never named.  A trailing colon (from the
message's own "path: Permission denied") is stripped now.

- THE STICKY BIT IS THE POINT.  /usr/share/man/man3 is drwxrwxr-t, so only
  a file's OWNER may replace it -- and ExtUtils::Install replaces by
  unlinking first.  The file belongs to p_xml-parser, an older account for
  the same module (this one is p_perl-xml-parser, a different book anchor).
  No directory grant can ever fix that, which is why six rounds did not.
- takeover_files_from_log now reads perl's wording -- `Cannot forceunlink
  <path>`, `Can't unlink/remove/rename <path>` -- as a whole token, colons
  and all.  The file is handed to the package that is installing it.
- When two or more files move from an account whose name is this one's
  minus a language prefix (xml-parser <- perl-xml-parser), the box says
  they are one upstream module under two anchors and offers
  `packagemanager remove xml-parser --purge --run` for afterwards.
- Tested: both wordings extracted with their colons intact.

## 1.14.339 -- install_last is written BEFORE the build

The answer to 1.14.338's open question, and the reason the stack needed a
package named by hand.

- lfs-helper copies the script to `install_last` BEFORE running it ("RECORD
  WHAT IS INSTALLED BEFORE OVERWRITING THE RECORD").  So a build that dies
  at configure leaves one behind.  `User.state`, with no manifest and a page
  that declares no programs or libraries to check -- cairomm is exactly that
  -- then falls through to `if self.meta.get("name_version"): installed`.
- cairomm-1.0 failed at configure with 0 files tracked, was recorded
  installed by that rule, and every later plan skipped it as a dependency
  that was already there.  pangomm then failed on
      Run-time dependency cairomm-1.0 found: NO
  and only naming cairomm by hand got the chain moving.
- `_install_finished(u)`: a manifest with real paths, or `.pkgusr-installed`
  (the marker the runner writes AFTER a successful install), is evidence.
  A script copied in before the build is not.  The planner skips a
  dependency only with that evidence; without it the package goes into the
  plan, and the plan says so:
      N package(s) are recorded as installed but have no finished-install
      record: cairomm-1.0
- Tested end to end with three shapes: install_last only (planned),
  .pkgusr-installed (skipped), a manifest (skipped).
- NOT changed: `state` itself, which many commands read.  The rule here is
  the PLANNER's, where a wrong "installed" costs a broken chain and a
  needless rebuild costs minutes.

## 1.14.338 -- "recorded as installed" is not "on disk"

pangomm could not find cairomm-1.0, and the box said cairomm "IS installed
here ... if the .pc is absent, it installed without it".  Two very
different things hide behind that: a package that installed and later lost
a file, and one that is RECORDED as installed and put nothing on disk (a
build that failed after its account and home were made).  The manifest
answers it in one read, so the box now reads it:

  * manifest empty        -> "nothing of it is on disk.  Its last build did
                             not finish, and whatever marked it installed
                             was wrong."
  * manifest, but no .pc  -> "records N file(s), and NONE of them is a .pc"
  * manifest with .pc     -> each one printed, "(on disk)" or "MISSING from
                             disk", and both the rebuild and the
                             pkg-config-path checks

Tested against all three shapes.

STILL OPEN on that machine: why cairomm-1.0 was skipped as installed at
all.  Its previous build failed in the BUILD phase with 0 files tracked,
which `state` should read as "not installed" (no manifest, no
install_last).  Either something wrote install_last for a build that never
installed, or a DIFFERENT cairomm (the 1.16 API is its own package) is
being mistaken for it.  The next run's box will say which.

## 1.14.337 -- the build named the option; now the tool reads it

    Run-time dependency Boost found: NO (tried system)
    ERROR: Building the test programs requires Boost Test ... and Fontconfig.
    Install them or use -Dbuild-tests=false or -Dbuild-tests=if-dependencies-found

- cairomm stops at configure over TEST programs, which want Boost -- and
  Boost is in avoid.stack on purpose.  The dependency is never coming; the
  option meson prints is the whole answer, and it was on the screen while
  the chain sat stopped.
- `_meson_opt_from_log` takes the FIRST `use -D<opt>=<value>` the build
  suggested, adds it to the script's `meson setup` line (old script kept as
  .bak-<date>) and the retry loop runs the phase again.  Only an option the
  build itself named, only one that turns something OFF (=false, =disabled,
  =no, =if-dependencies-found), only once.  The gate lets such a failure
  reach the loop, and the "no repair attempted" line no longer claims the
  only repairs are permissions.
- A regenerated script loses the edit, so the note prints the machine.conf
  section to make it permanent -- and machine.conf now ships
  build-tests = false for cairomm-1.0, pangomm-2.48 and glibmm-2.68, which
  are the three in this chain with the same Boost test dependency.
- Tested: the option is added once, the second call is a no-op, and a
  suggestion that turns something ON is refused.

## 1.14.336 -- the test suite was in the BUILD block all along

XML::Parser died in the BUILD phase:

    make: *** [Makefile:1005: test_dynamic] Error 2
    Failed 60/62 test programs.

- Every Perl module in BLFS uses "the standard build and installation
  instructions", which are ONE block:
      perl Makefile.PL &&
      make &&
      make test
  The test suite is not a block to skip -- it is the last LINE of the block
  that builds the package, joined with &&.  So the block-level test filter
  could never see it, and every perl module on this machine has been
  running its test suite inside the build.  Class::Inspector's passed,
  which is why nobody noticed; XML::Parser's fail (60 of 62 files cannot
  load the module) and took the gparted chain with them.
- _strip_test_lines drops such a line, leaves the book's own text in a
  comment above it, and removes the now-dangling `&&` from the line before.
  A block that is ONLY tests still goes through the block-level guard with
  its reason.  `--test` (PKGUSR_TESTS=1) still runs the suite -- in the
  TEST phase, where a failure is reported and not fatal.
- Checked against seven blocks: the perl one, a plain configure+make, a
  bare `make check`, `make && LC_ALL=... make check_local`, `make install`,
  LVM2's two-target install, and meson+ninja+`ninja test`.
- Script format v19, so every generated script is rebuilt from the book.

Worth knowing: XML::Parser's tests failing to LOAD the module may mean its
Expat binding is not linking to the installed expat.  It is not in the way
of the build any more; after the install, check it:
    perl -MXML::Parser -e 'print "ok\n"'

## 1.14.335 -- a PDF that was never built is not a failed install

- parted installed 97 files -- every binary, every library -- and then
  failed:
      install: cannot stat 'doc/parted.pdf': No such file or directory
  The book's last line is
      install -v -m644 doc/{FAT,API,parted.{html,txt,pdf,ps,dvi}} \
              /usr/share/doc/parted-3.7
  and parted.pdf/ps/dvi and API exist only when texlive built them.
  texlive is in avoid.stack, so they never exist here -- for parted, and
  for every other page with a doc block like it.
- The install PHASE now defines an `install` function (and only that phase,
  which runs in a child process of its own -- nothing outside ever sees
  it).  For a destination under share/doc it runs the book's command
  unchanged first; only if that fails does it retry without the sources
  that are not there, and say which they were.  Everything else goes
  straight to /usr/bin/install.  A doc command that fails for any OTHER
  reason is re-run and its real error reported.
- Tested: the book's block with two files missing (installs the two that
  exist, rc 0, names the others), all sources missing, `-m 644` as two
  words, `install -dm755` on a doc directory, and a non-doc destination.
- kernel.conf ships CONFIG_SET="LEGACY_TIOCSTI=n EXFAT_FS=m" -- the kernel
  half of exfatprogs, and what this machine already has.  (It was the only
  difference left in kernel.conf.new.)

## 1.14.334 -- `mount -o remount,dev /tmp` in an install phase

LVM2 stopped the gparted chain with

    mount: /tmp: must be superuser to use mount.
    !! phase 'install' FAILED (exit 32)

and the report said "no line matched the usual error patterns".

- WHERE IT CAME FROM.  BLFS 13.0's LVM2 page has three blocks between the
  build and the install: a partial install for the test suite, then
  `mount -o remount,dev /tmp`, then `LC_ALL=... make check_local`.  The
  middle one prepares /tmp so the TESTS may create device nodes.  All three
  went into the install phase.
- `make check_local` was missed by the test filter for two reasons, both
  now fixed: the pattern wanted a word boundary after "check" (and
  "check_local" has none), and it did not allow the `LC_ALL=...` in front.
- A new rule, judged on the commands and not on the prose: a block
  containing mount, umount, modprobe, insmod, mknod, swapon or swapoff is
  never part of installing a package.  A package user cannot run those and
  no collector group can grant them; they are the system's business.  The
  script says so where the block would have been.
- lfs-helper recognises "must be superuser" and the like: it names the line
  and says the step wanted something root-only, instead of falling through
  to "no pattern matched".
- apps.stack: `book gparted ignore=lvm2`.  LVM2 is only RECOMMENDED by
  parted, and this laptop has no logical volumes.
- Tested: the block classifier against all seven blocks of the LVM2 page
  (mount -> root-only, check_local -> test, install/configure -> kept).

## 1.14.333 -- the wpa service reads one directory; we wrote the other

The boot log, not dhcpcd:

    Starting dhcpcd on the wlp3s0 interface...                      FAIL
    wpa_supplicant configuration file
      /etc/sysconfig/wpa_supplicant-wlan0.conf not present          FAIL
    Bringing up the eth0 interface... Interface eth0 doesn't exist. FAIL

- THE PATH.  This machine's wpa service reads
  /etc/sysconfig/wpa_supplicant-<iface>.conf; net-wifi wrote and looked in
  /etc/sysconfig/wpa_supplicant/ -- the subdirectory other bootscript
  releases use.  So wpa_supplicant never started, nothing associated, and
  dhcpcd had no link to ask on.  The path is now READ out of $svcdir/wpa
  ("the wpa service reads: ...") and used for the check and for COPY_WPA;
  a config in either layout is found and copied to the one that is read.
- Per interface, the step now says whether the config the service will look
  for exists, and prints the one-line copy when it does not.
- DHCP_START without -b is reported: dhcpcd in the foreground waits for a
  lease on a wireless link that is not associated yet, which is the
  "Starting dhcpcd ... FAIL" line.  Our writer has always used -b.
- A config for an interface the kernel does not have is a FAIL line at
  every boot.  It is reported with the sed that turns ONBOOT off, and
  DISABLE_MISSING=yes in net-wifi.conf does it for all of them (backed up;
  nothing is deleted -- the card may be back tomorrow).
- Tested in a sandbox with a fake service script, a fake /sys/class/net and
  a temporary /etc/sysconfig: the path is detected, the copy lands where
  the service reads, and a stale eth0 file is reported.

## 1.14.332 -- ExtUtils::Install says it in its own words

- File::ShareDir stopped the plan with
      ERROR: Can't create '/usr/lib/perl5/5.42/site_perl/File'
      Do not have write permissions on '/usr/lib/perl5/5.42/site_perl/File'
  and the box said "no automatic repair attempted: the failure does not
  look like a permission or missing-directory problem".  It is exactly a
  permission problem; ExtUtils::Install simply never writes the words
  "Permission denied" for it.  Two greps were blind to it:
    * the _perm_ish gate (so zero rounds ran), and
    * unwritable_dirs_from_log's tail filter (so even a round would have
      had nothing to grant).
  Both now know `Can't create '<path>'`, `Do not have write permissions`
  and `Cannot mkdir`.  Checked against the real log text: the gate fires
  and the extractor yields /usr/lib/perl5/5.42/site_perl, the directory
  the grant needs.
- Round two of the same lesson as 1.14.331: a Perl module's install writes
  into three trees owned by three different packages, and every one of them
  reports the refusal differently.

## 1.14.331 -- perllocal.pod is the info/dir of the perl tree

- `perl-class-inspector` installed both its modules and both its man pages
  and was then reported FAILED, for a line make itself had marked
  "(ignored)":
      /usr/lib/perl5/5.42/core_perl/perllocal.pod: Permission denied
  Every Perl module APPENDS to that file in its doc_install step, so it
  belongs to whichever module was installed first (p_xml-parser, 664, group
  p_xml-parser) and every module after that cannot write it.  Granting the
  DIRECTORY to the perl collector group -- which the auto-repair did --
  cannot help: the file's own group is one package's.
- It is in shared_files_list now, with the info/dir family: written by many
  packages, installed by none.  share_shared_files makes it root:install
  664, which every package user can append to.  The version is globbed
  (/usr/lib/perl5/*/*/perllocal.pod).
- shared_file_dirs SKIPS the perl directories: the file is shared, the
  directory is not -- /usr/lib/perl5/<ver>/core_perl is p_perl's install
  directory and is in its manifest.  Handing it to root:install would make
  `verify` right to complain.
- The "exited 0 but the log says otherwise" gate no longer fails a phase
  for a shared registry file it could not update.  It says so, runs
  share_shared_files, and lets the package's own files stand.  A real
  `install: cannot create ...: Permission denied` still fails, tested
  against both logs.

## 1.14.330 -- an installed dependency is not a thing to upgrade

- `install gparted --run --recursive` planned FIFTY-THREE packages: gparted,
  its missing dependencies -- and updates of bubblewrap, alsa-lib, gtk3,
  gtk4, librsvg, glycin, GnuTLS and thirty more that were installed and
  working, purely because the book had moved on.  Asking for one program is
  not asking to rebuild the desktop, and each rebuild is a chance to break
  a machine that was fine.  A DEPENDENCY that is installed is now left
  alone whatever its version; a package NAMED on the command line is
  unchanged; `--update-deps` restores the old behaviour.  The plan says how
  many it left and how to move them on purpose.
  (Unit-tested: gparted with gtk3 installed-but-behind plans 2 packages,
  and 3 with --update-deps.)
- exfatprogs is a `tar` entry now, not `book`: the BLFS index carries no
  exFAT package at all (checked).  1.4.2 from the project's release
  tarball, ./configure with an autogen.sh fallback.  The relan/exfat the
  book mentions is the FUSE implementation -- a different thing, and only
  for a kernel without EXFAT_FS.

## 1.14.329 -- gparted

- apps.stack: `book gparted`, last in the file (it is the heaviest entry --
  the planner brings gtkmm3 and parted).  Confirmed a BLFS page against the
  stable index: Gparted-1.7.0.
- It has no graphical privilege step here: the book's page uses polkit and
  polkit is avoided on this machine (it arrives only through colord and
  systemd).  So: run `gparted` from a ROOT terminal inside the session.
  The comment in the stack says so.
- The filesystem tools it drives are their own packages; exfatprogs and
  btrfs-progs (services.stack) are what stop entries being greyed out.

## 1.14.328 -- exfatprogs

- services.stack: `book exfatprogs` (mkfs.exfat, fsck.exfat, exfatlabel),
  beside btrfs-progs.  No `when=`: the card that needs it is not in the
  machine when the stack runs.  The kernel side stays separate --
  `lfs-kernel enable exfat` sets EXFAT_FS=m.
- Not tested against the book here: if the page's anchor is not
  `exfatprogs`, the stack says NOT IN BOOK and `blfs search exfat` gives
  the real one.

## 1.14.327 -- net-wifi writes what holds no secret, and prefers an antenna

- `cfg net-wifi` reported and wrote nothing, so a deleted
  /etc/sysconfig/ifconfig.<iface> meant pasting a file out of its output.
  It now reads stacks/net-wifi.conf and, with WRITE=yes, writes that file
  for every wireless interface that has none -- marked as ours, never over
  one of yours.  The wpa config is still never written: it holds the key.
- PREFER (patterns, best first) decides the dhcpcd route metric: the first
  interface PRESENT gets METRIC_PREFERRED, the rest METRIC_OTHER, so a USB
  antenna takes over while it is plugged in and the built-in card carries
  on when it is gone.  A file the step wrote is re-metered when PREFER
  changes (backed up); one of yours is reported, not edited.
- USB_RENAME writes a udev rule naming an adapter by its USB ids
  (0cf3:9271 -> wl-ext), because its bus name changes with the socket and
  ifconfig.<name> cannot follow.  It applies when the device next appears.
- COPY_WPA copies an existing wpa_supplicant-<iface>.conf to an interface
  that has none (chmod 600), and says so every time -- a key is duplicated.
- A config naming an interface the kernel does not have is now reported.
- diag.stack: usbutils and pciutils (lsusb, lspci) -- the first commands
  for a device that did not appear.
- Tested with a fake /sys/class/net (NET_WIFI_SYSFS) and a temporary
  /etc/sysconfig: first write, the metric flip when the preferred interface
  appears, the wpa copy, the orphan-config note, the udev rule text.

## 1.14.326 -- a build needs --run, a module can be loaded, a scan is pruned

- `lfs-kernel` alone no longer builds.  It prints what a build WOULD do --
  version, tree state (fetch / continue / already built), config source and
  CONFIG_SET, where the image and modules go, firmware, headers,
  v4l2loopback -- and says `--run`.  `--run` is taken from anywhere on the
  line.  An hour of compiling that replaces the booting kernel should not
  start from a bare word; every other tool here already waited.
- `lfs-kernel load <module> [--boot]` / `unload`: modprobe, confirm it in
  /proc/modules (and say when a symbol is built IN rather than missing),
  show the dmesg lines that mention it or firmware, and with --boot add it
  to /etc/sysconfig/modules (backed up, no duplicates).  `modules` points at
  it instead of telling people to type modprobe themselves.
- `reload-pkg-list` scans with its own pruned find instead of the hint's
  `list_package`: -xdev, and never /proc, /sys, /dev, /run, /tmp, /var/tmp,
  /var/cache, /mnt, /media, the snapshots, /sources, /build or the PACKAGE
  SOURCE ROOTS.  That last one is where the time went -- ninety unpacked
  source trees, the kernel's own among them.  Still run as the package user
  (so unreadable directories are skipped), with a line saying so and
  `--root` for the thorough scan.  The seconds are now printed.
- Tested: the plan for an already-built tree, load/unload with a stub
  modprobe and the boot file, the pruned find, py_compile / bash -n.

## 1.14.325 -- where are we, and a firmware report that needs no network

- `lfs-kernel status`: what is running and what is known to boot, whether
  the tree's .config carries every CONFIG_SET entry, whether the build is
  FINISHED / UNFINISHED (object files, no current image) / not started, how
  many modules are in the tree and in /lib/modules, what the ESP holds, and
  whether the installed config differs from the tree's.  Reads only; no
  network; works with the ESP unmounted.  Written because an interrupted
  build leaves nothing on the machine that says how far it got.
- `firmware --missing` asked kernel.org which kernel is newest, for a
  question /lib/modules and the boot log answer -- and EXITED on a machine
  with no network.  It uses the running kernel's version now.
- Tested: status against a tree with objects only and with a bzImage,
  CONFIG_SET read-back, the unmounted-ESP path.

## 1.14.324 -- a typo built a kernel, and the command line lost to the file

Two bugs in lfs-kernel's argument handling, both old, both found by one
paste: `lfs-kernel search AR9271` rebuilt and reinstalled 7.2.6.

- ANY unrecognised word became VERSION.  It is now refused, with the
  command list and a did-you-mean; only `latest` or something shaped like
  7.2.6 is a version.  `search` and `set` became real top-level commands
  (they are what a person types) and go to `config search` / `config set`.
- WORSE: `VERSION="$1"` was set BEFORE `. "$CONF"`, and kernel.conf's own
  VERSION= then overwrote it.  So `lfs-kernel 6.12.40` built whatever the
  file said (latest, here) and `lfs-kernel verify 7.2.4` reported on another
  kernel -- both documented, neither working, since the config file grew a
  VERSION line.  The command line is re-applied after the source now.
- `lfs-kernel prune` is named in two comments and has never existed; the
  comments are corrected rather than the command invented.
- Tested: unknown word refused, search alias, an explicit version surviving
  the config file.

## 1.14.323 -- hardware by name, and the modules a kernel really has

- `lfs-kernel enable <name>`: a table of hardware (ath9k-htc, ath9k, ath10k,
  ath11k, alx, atl1c, iwlwifi, rtl8xxxu, bluetooth-usb, btrfs, exfat, ntfs3,
  nvme, usb-serial, v4l2-usb) -> the symbols AND the firmware it needs,
  written into CONFIG_SET and FIRMWARE_ONLY.  A bare symbol works too: the
  tree says whether it is tristate (=m) or bool (=y).  `--list` shows them.
- `lfs-kernel modules [text]` -- what /lib/modules holds for this kernel,
  what is built in, what is loaded, with each module's description.
- `config search` now matches a symbol's NAME or its PROMPT and prints the
  prompt.  It used to list every symbol of every Kconfig file that merely
  mentioned the word: 40 lines of MIPS console options for "atheros".
- `config save [--good]` seeds the archive from the running kernel without a
  build -- what CONFIG_FROM=last-good needs before the first build ever runs.
  `config from <source>` sets CONFIG_FROM and refuses last-good when there
  is none.  One writer (`_conf_set_var`) for every kernel.conf edit.
- Tested: enable (name, bare symbol, unknown), search prompts, save/from,
  modules against a fake /lib/modules.  No kernel built here.

## 1.14.322 -- btrfs-progs when it applies, and the kernel configs are kept

- Stack entries take `when="<shell>"`: judged and run only where that
  command succeeds.  `book btrfs-progs when=...` is in services.stack --
  mounted btrfs, or a btrfs partition on any disk (so it is right in a
  chroot too).
- lfs-kernel keeps every config it builds with in /etc/pkgusr/kernel-configs
  (root's, outside the tree, so `prune` and `packagemanager remove linux`
  cannot take it): `config-<ver>-<date>` (newest CONFIG_KEEP=5),
  `last-good.config` and `prev-good.config` -- the last two that BOOTED,
  rotated where last-good is written, i.e. only from a kernel that ran.
  The archive is written BEFORE the compile, so a build that dies keeps its
  answers.
- CONFIG_FROM takes last-good | prev-good | saved, and `running` falls back
  to last-good instead of exiting when /proc/config.gz is unreadable.
- `lfs-kernel config` -- show | list | diff | search <text> | set SYM=VAL |
  unset SYM.  set/unset edit CONFIG_SET in kernel.conf with a backup;
  search reads the current config and the tree's Kconfig files and says
  that a NET_VENDOR_*/WLAN_VENDOR_* symbol alone builds no driver.
- Tested: the config subcommands against a fake tree and config directory
  (show/list/diff/search/set/unset), stack parse of the when= entry,
  py_compile / bash -n.  No kernel was built here.

## 1.14.321 -- git reinstall, a stack on the svn book, @setup

- `install <gitpkg> --reinstall [--clean]` builds from the package's own
  script and never asks the book.  It used to ask three times (map,
  `blfs debug`, `blfs search`), take a minute and say "not in the BLFS
  book" for imv.  A stack git/tar entry that was never built is found too.
  `book_version` remembers a miss, so no name is looked up twice.
- `from-book <selector>` in a stack file: its book entries read that book
  (versions, deps, scripts) -- permanently, so `update` and `info` agree.
  Deps outside the stack keep their own book; a page only the stack book
  has is read from it.  `blfs path` resolves a selector to the cached file
  once per run; `stack`/`update --stack` refresh it (`blfs fetch`) once.
  One version map per book (`book-versions-<md5>.json`).  The default map
  is the default book, no longer "newest file on disk" -- that would have
  become svn the moment it was fetched.  media.stack now says `from-book
  svn`.  NOT tested against a real svn book: check the selector exists
  (`blfs books --discover`).
- `stack` prints the avoid COUNT; `stack <name> --avoided` lists them.
- app-users.conf `@setup <account|*> <cmd|URL|script>`: runs as the account,
  once per line text (`/var/lib/pkgusr/app-setup/<account>`),
  `APP_USERS_RERUN=1` repeats.
- Tested: py_compile, bash -n, stack parse (media entries only get svn
  inside sway), `--avoided`, the git path with stubs.  Suite not run.

## Deferred tool work

None of this blocks the machine.

- Three functions move stack files (Makefile, chroot refresh, `--take-new`);
  they should be one, and the whole `.new` mechanism deserves rethinking
  around a single source of truth.
- Should the CONFIGURE phase run as root? Every BLFS "Configuring" section is
  written for root. Files it creates would become root-owned, which the file
  tracking does not expect. Decide at the start of a session, not the end.
- `needs=` is set for sway only; the other git entries' dependencies are
  discoverable only by building them. Each such failure deserves a line in
  the stack, not a package installed by hand.
- `--check-refs` cannot see tar URLs. A `have=`-style check for tarballs
  would close the gap libnftnl exposed.
- The preamble of the suite (everything before block 1) always runs, and a
  block that needs a variable an earlier block computed dies on `set -u`
  rather than skipping. Only tool-path assignments are hoisted.
- The `modules` source needs `modprobe`/`modinfo` (kmod) and a mounted
  /sys; without either it falls back to the boot list silently apart from a
  header line. It was tested with stubs here, never against real kmod.
- The "busy tree" test is flaky: it races a `sleep` in the process table and
  should use a private marker.
- The whole-book invariants (954 scripts, 0 syntax errors, 0 empty install
  phases) have caught or confirmed nearly every filter change. Extend them to
  build phases, listing the known-empty pages by name.
- A BLFS-SysV counterpart tool: apply 12.4's init differences to 13.x pages.
  `blfs diff-init` is the survey that would drive it.
