# lfs-pkgusr -- install the package-user toolchain.
# AI-modified: Claude Opus 5.5 (1.14.638)
#
#   make install                    -> /usr
#   make install PREFIX=/usr/local  -> /usr/local
#   make uninstall
#   make clean                   -> scratch files, not installed ones
#   make check                   -> run the regression tests
#
# DESTDIR is honoured, so this works for staged installs and for installing
# into a tree that is not the running system:
#   make install DESTDIR=/mnt/lfs PREFIX=/usr

# /usr, not /usr/local: these tools ARE the system's package management -- the
# chroot invokes them by name, and packagemanager runs lfs-helper pm-install
# off $PATH, which does not include /usr/local everywhere.
PREFIX      ?= /usr
DESTDIR     ?=
BINDIR      := $(DESTDIR)$(PREFIX)/bin
SHAREDIR    := $(DESTDIR)$(PREFIX)/share/lfs-pkgusr
COMPDIR     := $(DESTDIR)$(PREFIX)/share/bash-completion/completions
MANDIR      := $(DESTDIR)$(PREFIX)/share/man/man1
MAN7DIR     := $(DESTDIR)$(PREFIX)/share/man/man7
SYSCONFDIR  ?= $(DESTDIR)/etc

# The four tools, the book merger, and the phase runner every generated
# install script sources (it goes in bin so `. lfs-phases` finds it on PATH,
# on the host, in the chroot and on the built system alike).
TOOLS       := lfs lfs-helper packagemanager usermanager blfs lfs-sysvbook lfs-phases lfs-kernel lfs-backup
# WHAT A RELEASE DROPPED (1.14.603).  An unzip over the repo keeps it, and
# `make install` copied it into /etc/pkgusr/stacks again ("modules-off is
# back").  Not installed, removed from /etc/pkgusr/stacks, and named for a
# `git rm` while the repo still has it.  ONE list: add to it, never re-ship.
DROPPED     := stacks/modules-off.sh packagemanager_install
COMPLETION  := lfs-completion.bash
TESTS       := test_lfs_crosschain.sh

INSTALL     ?= install

# Directories are created with mkdir -p, NEVER `install -d`.
#
# `install -d` applies its mode to a directory that ALREADY EXISTS, so
# installing the tools re-moded /usr/bin from 775 to 755 and silently broke
# the package-user system: package users are in group install and need
# group-write on the install directories.  The next build then failed with
# permission errors that had nothing to do with the package.
# mkdir -p leaves an existing directory exactly as it is.
MKDIR       ?= mkdir -p

.PHONY: all install uninstall check stamp clean help man

# MAN PAGES FROM THE HELP (1.14.562): `<tool> --help` is the one place the
# usage is written, so the page is made from it at install time and can
# never say something the tool does not.  NAME is the help's own one-liner:
# what follows " -- " on its first such line, or argparse's description.
# A help that writes to stderr fails the install -- 1.14.561's ran two
# commands out of backticks in its text.  (`info <tool>` shows the same
# page: info falls back to man.)
# EVERY "-" IS "\-" (1.14.564): groff prints a bare "-" as a typographic
# hyphen (U+2010), so `man lfs-pkgusr` copied from SEE ALSO, or an option
# copied from a page, did not work.  One filter for every page made here;
# the "\-" already written (NAME's separator) stays one.
MANESC = sed -e 's/-/\\-/g' -e 's/\\\\-/\\-/g'

# A README SECTION ON A TOOL'S PAGE TOO (1.14.638): "its nice that its
# within the readme, can we add it to man/info page?" -- `man packagemanager`
# (and `info packagemanager`) is where one looks after a month away, not
# the middle of lfs-pkgusr(7).  A line  <!-- man: <tool> <tool> -->  above
# a README heading puts that section, to the next heading of its level, on
# those tools' pages as a section of its own.  One text: the README's.
define MANSECT
/^<!-- man: .* -->[ ]*$$/ { s = $$0; sub(/^<!-- man: /, "", s); sub(/ -->[ ]*$$/, "", s); want = index(" " s " ", " " t " ") > 0; next }
want && !on && /^##+ / { on = 1; lv = index($$0, " "); print "## " substr($$0, lv + 1); next }
on && /^##+ / && index($$0, " ") <= lv { on = 0; want = 0 }
on { print }
endef
export MANSECT

define MKMAN
t="$$1"; v="$$2"; out="$$3"; \
err="$$(NO_COLOR=1 ./$$t --help 2>&1 >/dev/null </dev/null)"; \
[ -z "$$err" ] || { echo "    !! $$t --help wrote to stderr: $$err" >&2; exit 1; }; \
help="$$(NO_COLOR=1 ./$$t --help 2>/dev/null </dev/null | sed 's/\x1b\[[0-9;]*m//g')"; \
desc="$$(printf '%s\n' "$$help" | awk '!f && /^[^ ].* -- / {sub(/^[^ ].* -- /, ""); f=1; d=$$0; next} f && NF {d=d " " $$0; next} f {exit} END {sub(/\. .*/, ".", d); print d}')"; \
[ -n "$$desc" ] || desc="$$(printf '%s\n' "$$help" | awk 'NR>1 && prev=="" && NF && $$0 !~ /^ / {print; exit} {prev=$$0}')"; \
{ printf '.TH %s 1 "%s" "lfs-pkgusr %s" "lfs-pkgusr"\n' "$$(printf %s "$$t" | tr a-z A-Z)" "$$(date +%Y-%m-%d)" "$$v"; \
  printf '.SH NAME\n%s \\- %s\n' "$$t" "$$(printf %s "$$desc" | sed 's/\\/\\e/g')"; \
  printf '.SH DESCRIPTION\n.nf\n'; \
  printf '%s\n' "$$help" | sed -e 's/\\/\\e/g' -e "s/^\([.']\)/\\\\\&\1/"; \
  printf '.fi\n'; \
  awk -v t="$$t" "$$MANSECT" README.md | awk "$$MD2MAN"; \
  printf '.SH SEE ALSO\n'; \
  { for o in $(TOOLS); do [ "$$o" = "$$t" ] || printf '%s(1)\n' "$$o"; done; \
    printf 'lfs-pkgusr(7)\nlfs-pkgusr-build(7)\n'; } | paste -sd, - | sed 's/,/, /g'; \
  printf '.PP\nHow to build a system: lfs-pkgusr(7) for the overview and the quick way,\nlfs-pkgusr-build(7) step by step.\n'; \
} | $(MANESC) > "$$out"
endef

# THE GUIDES AS PAGES (1.14.563): "a clear info about how to create a
# system, quick one and detailed one -- maybe make that from the readme".
# README.md becomes lfs-pkgusr(7) (what it is, the quick build, the
# reference) and BUILD.md lfs-pkgusr-build(7) (the build, step by step) --
# made at install time, so they say what the files say.  MD2MAN turns the
# Markdown they use into man: headings, lists, tables and code blocks.
define MD2MAN
function out(l) { if (l == ".PP" && (last == ".PP" || last ~ /^\.S[HS] / || last == "")) return; print l; last = l }
function esc(s) { gsub(/\\/, "\\e", s); return s }
function inl(s,    t, i, r) {
    s = esc(s)
    while (match(s, /\[[^]]*\]\([^)]*\)/)) {
        t = substr(s, RSTART, RLENGTH); i = index(t, "](")
        s = substr(s, 1, RSTART - 1) substr(t, 2, i - 2) " <" substr(t, i + 2, length(t) - i - 2) ">" substr(s, RSTART + RLENGTH)
    }
    r = ""
    while ((i = index(s, "**")) > 0) { r = r substr(s, 1, i - 1) (bold ? "\\fR" : "\\fB"); bold = !bold; s = substr(s, i + 2) }
    s = r s
    while (match(s, /`[^`]+`/))
        s = substr(s, 1, RSTART - 1) "\\fB" substr(s, RSTART + 1, RLENGTH - 2) "\\fR" substr(s, RSTART + RLENGTH)
    if (s ~ /^[.']/) s = "\\&" s
    return s
}
/^<!--.*-->[ ]*$$/ && !incode { next }
/^```/ { if (incode) { out(".fi"); out(".RE"); incode = 0 } else { out(".RS 2"); out(".nf"); incode = 1 }; next }
incode { l = esc($$0); if (l ~ /^[.']/) l = "\\&" l; print l; last = l; next }
intable && !/^\|/ { out(".fi"); out(".RE"); intable = 0 }
/^\|/ {
    if ($$0 ~ /^\|[-: |]+\|[ ]*$$/) next
    row = $$0; gsub(/^\| *| *\| *$$/, "", row); gsub(/ *\| */, "   ", row)
    if (!intable) { out(".RS 2"); out(".nf"); intable = 1 }
    out(inl(row)); next
}
/^# / { next }
/^## / { out(".SH " toupper(substr($$0, 4))); next }
/^### / { out(".SS " inl(substr($$0, 5))); next }
/^-+[ ]*$$/ { next }
/^> ?/ { sub(/^> ?/, ""); out(inl($$0)); next }
/^[-*] / { out(".IP \\(bu 2"); out(inl(substr($$0, 3))); next }
/^[0-9]+\. / { n = $$0; sub(/\. .*/, ".", n); out(".IP " n " 4"); sub(/^[0-9]+\. /, ""); out(inl($$0)); next }
/^[ \t]*$$/ { out(".PP"); next }
{ sub(/^[ \t]+/, ""); out(inl($$0)) }
END { if (incode || intable) { out(".fi"); out(".RE") } }
endef
export MD2MAN
define MKGUIDE
src="$$1"; name="$$2"; what="$$3"; v="$$4"; out="$$5"; \
{ printf '.TH %s 7 "%s" "lfs-pkgusr %s" "lfs-pkgusr"\n' "$$(printf %s "$$name" | tr a-z A-Z)" "$$(date +%Y-%m-%d)" "$$v"; \
  printf '.SH NAME\n%s \\- %s\n.SH DESCRIPTION\n' "$$name" "$$what"; \
  awk "$$MD2MAN" "$$src"; \
  printf '.SH SEE ALSO\n'; printf '%s(1)\n' $(TOOLS) | paste -sd, - | sed 's/,/, /g'; \
} | $(MANESC) > "$$out"
endef

all: help

help:
	@echo "make install [PREFIX=...] [DESTDIR=...]   install the tools"
	@echo "make uninstall [PREFIX=...]               remove them"
	@echo "make check                                 run the tests"
	@echo "make stamp                                 stamp the stack files with the tools' version"
	@echo "make clean                                 remove scratch files"
	@echo "make man [MANOUT=dir]                       the man pages only (default: ./man-preview)"
	@echo ""
	@echo "installs into: $(PREFIX)/bin"

install:
	@echo "==> tools -> $(BINDIR)"
	$(MKDIR) $(BINDIR)
	@# packagemanager_install is retired (1.12.0, folded into lfs-helper
	@# pm-install) -- sweep a previously installed copy off the system.
	@if [ -e "$(BINDIR)/packagemanager_install" ]; then \
	    rm -f "$(BINDIR)/packagemanager_install" \
	        && echo "    removed retired packagemanager_install"; \
	fi
	@# lfs-config is retired (1.14.291): lfs-backup replaces it.
	@if [ -e "$(BINDIR)/lfs-config" ]; then \
	    rm -f "$(BINDIR)/lfs-config" && echo "    removed retired lfs-config (now lfs-backup)"; \
	fi
	@for t in $(TOOLS); do \
	    if [ -f "$$t" ]; then \
	        $(INSTALL) -m 755 "$$t" "$(BINDIR)/$$t" && echo "    $$t"; \
	    else \
	        echo "    !! missing: $$t" >&2; exit 1; \
	    fi; \
	done
	@# THE STAMP RECORDS WHAT IS INSTALLED, so whoever installs writes it.
	@# It was written only by `lfs build-system install-tools`, which runs
	@# on a host against a chroot -- so on a BOOTED system every later
	@# `make install` left the stamp describing the old copies, and
	@# packagemanager announced "these tools differ from the copies on the
	@# host" and told the reader to run sync-tools on a host that no longer
	@# exists.
	@$(MKDIR) $(DESTDIR)/usr/share/lfs
	@{ echo '{'; 	   first=1; 	   for t in $(TOOLS); do 	       [ -f "$$t" ] || continue; 	       m=$$(md5sum "$$t" | cut -d' ' -f1); 	       [ $$first = 1 ] || echo ','; first=0; 	       printf '  "%s": "%s"' "$$t" "$$m"; 	   done; echo; echo '}'; } > $(DESTDIR)/usr/share/lfs/tool-stamps.json
	@echo "    recorded $(DESTDIR)/usr/share/lfs/tool-stamps.json"
	@echo "==> stacks -> $(DESTDIR)/etc/pkgusr/stacks"
	$(MKDIR) $(DESTDIR)/etc/pkgusr/stacks
	@# A STACK FILE IS THE USER'S.  This overwrote it unconditionally, so
	@# `make install` silently undid every edit -- and the edits are the
	@# point of the file: which packages to avoid, which refs to pin.  A
	@# user who had just removed `avoid ruby` would have had it back, and
	@# the build would have failed the same way again with no explanation.
	@# Install it when it is missing; otherwise keep theirs and leave the
	@# new one alongside for comparison.
	@# ...but only a file the user has ACTUALLY edited.  Keeping every
	@# installed stack forever meant a shipped fix -- new entries, a
	@# corrected have= -- waited in a .new file for a manual merge, even
	@# when the user had never touched the file.  `packagemanager stack
	@# services` then ran three entries while the new one had six, and
	@# nothing said why.  So record what we shipped: if the installed copy
	@# still matches the last shipped copy, it is ours to update.
	@# package-fixes.conf is the TOOLS' file (its header: replaced with
	@# every release; yours go in machine.conf), like a check script.
	@# Kept as "yours" without a record, the [mpv] install_after for umpv
	@# sat in package-fixes.conf.new and mpv was rebuilt without it.
	@$(MKDIR) $(DESTDIR)/etc/pkgusr/stacks/.shipped
	@for f in stacks/*; do \
	    [ -f "$$f" ] || continue; \
	    case " $(DROPPED) " in *" $$f "*) continue ;; esac; \
	    b="$$(basename $$f)"; \
	    d="$(DESTDIR)/etc/pkgusr/stacks/$$b"; \
	    r="$(DESTDIR)/etc/pkgusr/stacks/.shipped/$$b"; \
	    if [ ! -e "$$d" ]; then \
	        $(INSTALL) -m 644 "$$f" "$$d" && cp -f "$$f" "$$r" \
	        && echo "    $$f"; \
	    elif cmp -s "$$f" "$$d"; then \
	        cp -f "$$f" "$$r"; echo "    $$b (unchanged)"; \
	    elif [ -f "$$r" ] && cmp -s "$$r" "$$d"; then \
	        $(INSTALL) -m 644 "$$f" "$$d" && cp -f "$$f" "$$r" \
	        && rm -f "$$d.new" \
	        && echo "    $$b (updated -- you had not edited it)"; \
	    elif [ "$${b%.sh}" != "$$b" ]; then \
	        cp -f "$$d" "$$d.bak"; \
	        $(INSTALL) -m 755 "$$f" "$$d" && cp -f "$$f" "$$r" \
	        && rm -f "$$d.new" \
	        && echo "    $$b (updated -- a check/cfg script is tool code; yours is $$b.bak)"; \
	    elif [ "$$b" = package-fixes.conf ]; then \
	        cp -f "$$d" "$$d.bak"; \
	        $(INSTALL) -m 644 "$$f" "$$d" && cp -f "$$f" "$$r" \
	        && rm -f "$$d.new" \
	        && echo "    $$b (updated -- the tools' own fixes; yours go in machine.conf; old one is $$b.bak)"; \
	    else \
	        $(INSTALL) -m 644 "$$f" "$$d.new" \
	        && echo "    $$b -> KEPT YOURS; new version saved as $$d.new"; \
	    fi; \
	done; true
	@# kernel.conf is a file to EDIT BEFORE building, so it is installed
	@# rather than written on first run -- and, like a stack file, an
	@# edited one is kept and the new one lands beside it.
	@# backup.conf: what lfs-backup carries.  Yours is kept, like kernel.conf.
	@# ...but only one you EDITED (1.14.483), the rule the stack files have:
	@# every new entry (your cron jobs, the sway folder) waited in a .new on
	@# the host, so the next archive was made from the old list.  The last
	@# shipped copy is recorded in .shipped/; an installed copy that still
	@# matches it is updated.  No record and an older release: updated, and
	@# yours is kept as backup.conf.bak.
	@if [ -f backup.conf ]; then \
	    $(MKDIR) "$(DESTDIR)/etc/pkgusr/.shipped"; \
	    d="$(DESTDIR)/etc/pkgusr/backup.conf"; r="$(DESTDIR)/etc/pkgusr/.shipped/backup.conf"; \
	    vn="$$(sed -n 's/^# AI-modified:.*(\([0-9.]*\)).*/\1/p' backup.conf | head -n1)"; \
	    vo="$$(sed -n 's/^# AI-modified:.*(\([0-9.]*\)).*/\1/p' "$$d" 2>/dev/null | head -n1)"; \
	    if [ ! -e "$$d" ] || cmp -s backup.conf "$$d"; then \
	        $(INSTALL) -m 644 backup.conf "$$d" && cp -f backup.conf "$$r" && echo "    backup.conf"; \
	    elif [ -f "$$r" ] && cmp -s "$$r" "$$d"; then \
	        $(INSTALL) -m 644 backup.conf "$$d" && cp -f backup.conf "$$r" && rm -f "$$d.new" \
	        && echo "    backup.conf (updated -- you had not edited it)"; \
	    elif [ ! -f "$$r" ] && [ "$$vo" != "$$vn" ] \
	         && [ "$$(printf '%s\n%s\n' "$$vo" "$$vn" | sort -V | head -n1)" = "$$vo" ]; then \
	        cp -f "$$d" "$$d.bak" && $(INSTALL) -m 644 backup.conf "$$d" && cp -f backup.conf "$$r" \
	        && rm -f "$$d.new" \
	        && echo "    backup.conf (updated from $${vo:-an older release}; yours is $$d.bak)"; \
	    else \
	        $(INSTALL) -m 644 backup.conf "$$d.new" \
	        && echo "    backup.conf -> KEPT YOURS ($$d.new)"; \
	    fi; \
	fi
	@# kernel.conf is MERGED, not kept aside: `lfs-kernel enable` writes your
	@# values into it, so it always differs, and every update left a .new
	@# nobody merged.  The shipped file with your values put back (lists
	@# included, your extra keys appended) replaces it; the old one is .bak.
	@# Only a file holding more than assignments still gets a .new.
	@# The shipped copy is recorded in .shipped/ (1.14.565): a value still
	@# exactly as we shipped it is our default, not yours, and follows the
	@# next release -- JOBS=-j14 had stayed "yours" for good.
	@if [ -f kernel.conf ]; then \
	    $(MKDIR) "$(DESTDIR)/etc/pkgusr/.shipped"; \
	    d="$(DESTDIR)/etc/pkgusr/kernel.conf"; t="$$d.merge.$$$$"; \
	    r="$(DESTDIR)/etc/pkgusr/.shipped/kernel.conf"; p=""; [ -f "$$r" ] && p="$$r"; \
	    if [ ! -e "$$d" ] || cmp -s kernel.conf "$$d"; then \
	        $(INSTALL) -m 644 kernel.conf "$$d" && cp -f kernel.conf "$$r" && echo "    kernel.conf"; \
	    elif bash ./lfs-kernel merge-conf kernel.conf "$$d" $${p:+"$$p"} > "$$t" 2>/dev/null \
	         && bash -n "$$t"; then \
	        if cmp -s "$$t" "$$d"; then \
	            echo "    kernel.conf (yours; nothing new shipped)"; \
	        else \
	            cp -f "$$d" "$$d.bak" && $(INSTALL) -m 644 "$$t" "$$d" \
	            && echo "    kernel.conf (merged: your values kept, the rest updated; old one is kernel.conf.bak)"; \
	        fi; \
	        cp -f kernel.conf "$$r"; rm -f "$$t" "$$d.new"; \
	    else \
	        rm -f "$$t"; \
	        $(INSTALL) -m 644 kernel.conf "$$d.new" \
	        && echo "    kernel.conf -> KEPT YOURS ($$d.new)"; \
	    fi; \
	fi
	@# A STACK ENTRY MAY HAVE A DIRECTORY.  The loop above takes files
	@# only, so stacks/systemtools/install_systemtools -- the package-user script
	@# the systemtools step runs -- was never installed, and the step would
	@# have failed with "missing .../systemtools/install_systemtools".  Copy the
	@# subdirectories too.  They are scripts, so they are UPDATED; an edited
	@# copy is kept beside it as .bak (the microphone update sat as .new).
	@for d in stacks/*/; do \
	    [ -d "$$d" ] || continue; \
	    case " $(DROPPED) " in *" $${d%/} "*) continue ;; esac; \
	    b="$$(basename $$d)"; \
	    $(MKDIR) "$(DESTDIR)/etc/pkgusr/stacks/$$b"; \
	    $(MKDIR) "$(DESTDIR)/etc/pkgusr/stacks/.shipped/$$b"; \
	    for f in "$$d"*; do \
	        [ -f "$$f" ] || continue; \
	        t="$(DESTDIR)/etc/pkgusr/stacks/$$b/$$(basename $$f)"; \
	        r="$(DESTDIR)/etc/pkgusr/stacks/.shipped/$$b/$$(basename $$f)"; \
	        if [ -e "$$t" ] && ! cmp -s "$$f" "$$t" \
	           && ! { [ -f "$$r" ] && cmp -s "$$r" "$$t"; }; then \
	            cp -f "$$t" "$$t.bak" \
	            && echo "    $$b/$$(basename $$f) updated -- yours is $$t.bak"; \
	        fi; \
	        $(INSTALL) -m 755 "$$f" "$$t" && cp -f "$$f" "$$r" && rm -f "$$t.new"; \
	    done; \
	    echo "    $$b/ ($$(ls -1 $$d | wc -l) file(s))"; \
	done; true
	@for x in $(DROPPED); do \
	    case "$$x" in stacks/*) ;; *) continue ;; esac; \
	    t="$(DESTDIR)/etc/pkgusr/$$x"; \
	    [ -e "$$t" ] || continue; \
	    rm -rf "$$t" "$$t.bak" "$$t.new" "$(DESTDIR)/etc/pkgusr/stacks/.shipped/$${x#stacks/}" \
	        && echo "    $${x#stacks/} removed (a release dropped it)"; \
	done; true
	@chmod 755 $(DESTDIR)/etc/pkgusr/stacks/*.sh 2>/dev/null || true
	@echo "==> bash completion -> $(COMPDIR)"
	@# Optional, and a missing one must not take the tools down with it:
	@# `install: cannot stat 'lfs-completion.bash'` aborted the whole target
	@# after the tools were already in place, so the run looked failed while
	@# most of it had succeeded.
	@if [ -f "$(COMPLETION)" ]; then \
	    $(MKDIR) $(COMPDIR); \
	    $(INSTALL) -m 644 $(COMPLETION) $(COMPDIR)/lfs; \
	    for t in blfs packagemanager usermanager lfs-helper; do \
	        ln -sf lfs "$(COMPDIR)/$$t"; \
	    done; \
	else \
	    echo "    skipped: $(COMPLETION) is not in this checkout"; \
	fi
	@echo "==> XDG profile for shared users -> $(SYSCONFDIR)/pkgusr/skel-u_xdg"
	$(MKDIR) $(SYSCONFDIR)/pkgusr/skel-u_xdg
	@if [ -f "$(SYSCONFDIR)/pkgusr/skel-u_xdg/.bash_profile" ]; then \
	    echo "    kept your existing .bash_profile"; \
	else \
	    $(INSTALL) -m 644 skel-u_xdg/.bash_profile \
	        "$(SYSCONFDIR)/pkgusr/skel-u_xdg/.bash_profile"; \
	    echo "    installed (XDG_RUNTIME_DIR is filled in on first use)"; \
	fi
	@echo "==> tests -> $(SHAREDIR)"
	$(MKDIR) $(SHAREDIR)
	@echo "==> man pages -> $(MANDIR)"
	@$(MKDIR) $(MANDIR)
	@v=$$(./lfs --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1); \
	for t in $(TOOLS); do \
	    set -- "$$t" "$$v" "$(MANDIR)/$$t.1"; \
	    $(MKMAN) && echo "    $$t.1"; \
	done
	@$(MKDIR) $(MAN7DIR)
	@v=$$(./lfs --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1); \
	set -- README.md lfs-pkgusr "build and keep an LFS/BLFS system with one user per package" "$$v" "$(MAN7DIR)/lfs-pkgusr.7"; \
	$(MKGUIDE) && echo "    lfs-pkgusr.7  (README.md)"; \
	set -- BUILD.md lfs-pkgusr-build "building a system, step by step" "$$v" "$(MAN7DIR)/lfs-pkgusr-build.7"; \
	$(MKGUIDE) && echo "    lfs-pkgusr-build.7  (BUILD.md)"
	@# the tool list, for an installed `lfs` (no Makefile beside it) to
	@# know what to refresh into the chroot
	@printf '%s\n' $(TOOLS) > $(SHAREDIR)/tools && echo "    tools (the list lfs refreshes into the chroot)"
# The tests are optional -- say so when they are absent, rather than hiding a
# real failure.  `2>/dev/null || true` hid both cases alike.
	@if [ -f "$(TESTS)" ]; then \
	    $(INSTALL) -m 644 $(TESTS) $(SHAREDIR)/ && echo "    $(TESTS)"; \
	else \
	    echo "    (not shipped: $(TESTS))"; \
	fi
	@# YOUR OWN TOOLS ARE INSTALLED BY THEIR STEP, NOT HERE (1.14.594).  This
	@# copies stacks/systemtools/ to /etc/pkgusr/stacks; /usr/bin/cursor stayed
	@# the old one -- "cursor dose not change the cursor".  Name the ones that
	@# differ from what is installed (or are new beside them), and the step.
	@d=""; m=""; any=""; \
	p="$$(sed -n 's/^[[:space:]]*collector_prefix[[:space:]]*=[[:space:]]*//p' \
	      "$(DESTDIR)/etc/pkgusr/packagemanager.conf" 2>/dev/null | tail -n1)"; \
	p="$${p%%[[:space:]]*}"; p="$${p%_}"; \
	case "$$p" in ""|*[!A-Za-z0-9_-]*) p=sysgroup ;; esac; \
	for l in $$(sed -n "s/^'file|\([^|]*\)|\([^|]*\)|\([^|]*\)|.*/\1|\2|\3/p" stacks/systemtools/install_systemtools); do \
	    n="$${l%%|*}"; r="$${l#*|}"; u="$${r%%|*}"; t="$${r#*|}"; \
	    [ "$$n" = systemtools ] && n="$${p}_tools"; \
	    f="$(DESTDIR)$${t:-/usr/bin}/$$n"; \
	    if [ -e "$$f" ]; then any=1; cmp -s "stacks/systemtools/$$u" "$$f" || d="$$d $$n"; \
	    else m="$$m $$n"; fi; \
	done; \
	[ -n "$$any" ] || m=""; \
	if [ -n "$$d$$m" ]; then \
	    echo ""; \
	    echo "==> the system tools (systemtools) are not the ones shipped here:"; \
	    [ -z "$$d" ] || echo "    changed:$$d"; \
	    [ -z "$$m" ] || echo "    new:$$m"; \
	    echo "    their step installs them:  packagemanager stack base --only systemtools --run"; \
	fi
	@l=""; for x in $(DROPPED); do [ -e "$$x" ] && l="$$l $$x"; done; \
	if [ -n "$$l" ]; then \
	    echo ""; \
	    echo "==> a release dropped these; this repo still has them (an unzip keeps"; \
	    echo "    what it does not ship).  Not installed.  Once, in the repo:"; \
	    echo "    git rm -r$$l"; \
	fi
	@echo ""
	@echo "Installed.  Check with:"
	@echo "    $(PREFIX)/bin/lfs --version"
	@echo "    $(PREFIX)/bin/lfs --help"

uninstall:
	@for t in $(TOOLS); do rm -fv "$(BINDIR)/$$t" "$(MANDIR)/$$t.1"; done
	@rm -fv "$(MAN7DIR)/lfs-pkgusr.7" "$(MAN7DIR)/lfs-pkgusr-build.7"
	@for t in lfs blfs packagemanager usermanager lfs-helper; do \
	    rm -fv "$(COMPDIR)/$$t"; \
	done
	rm -rfv $(SHAREDIR)
	@echo ""
	@echo "Left alone (they are yours):"
	@echo "    $(SYSCONFDIR)/pkgusr/skel-u_xdg/.bash_profile"
	@echo "    /usr/share/lfs        books, settings, snapshots"
	@echo "    /etc/pkgusr           packagemanager settings, kernel.conf, backup.conf"

check:
	@bash $(TESTS) ./lfs

# ONE ARTIFACT, ONE NUMBER -- and a rule a human has to remember is a rule
# that drifts.  The stack files each carry `# stack-version:`, the suite
# asserts it equals the tools' version, and it was ten releases stale before
# anyone ran the suite.  This stamps them from `lfs --version`, so cutting a
# release is `make stamp` rather than seven sed commands.
stamp:
	@v=$$(./lfs --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1); \
	[ -n "$$v" ] || { echo "cannot read a version from ./lfs"; exit 1; }; \
	for f in stacks/*.stack; do \
	    grep -q '^# stack-version:' "$$f" \
	        || { echo "$$f has no stack-version line -- add one"; exit 1; }; \
	    sed -i "s/^# stack-version: .*/# stack-version: $$v/" "$$f"; \
	done; \
	echo "stamped $$(ls stacks/*.stack | wc -l) stack file(s) with $$v"

# Nothing here is compiled, so clean removes only what running the tools here
# leaves behind: Python bytecode and the test suite's scratch directories.
# It never touches an installed tree -- that is what uninstall is for.
# The pages alone, to look at before installing: man ./man-preview/lfs.1
MANOUT ?= man-preview
man:
	@$(MKDIR) $(MANOUT)
	@v=$$(./lfs --version | grep -oE '[0-9]+\.[0-9]+\.[0-9]+' | head -1); \
	for t in $(TOOLS); do \
	    set -- "$$t" "$$v" "$(MANOUT)/$$t.1"; \
	    $(MKMAN) && echo "    $(MANOUT)/$$t.1"; \
	done; \
	set -- README.md lfs-pkgusr "build and keep an LFS/BLFS system with one user per package" "$$v" "$(MANOUT)/lfs-pkgusr.7"; \
	$(MKGUIDE) && echo "    $(MANOUT)/lfs-pkgusr.7"; \
	set -- BUILD.md lfs-pkgusr-build "building a system, step by step" "$$v" "$(MANOUT)/lfs-pkgusr-build.7"; \
	$(MKGUIDE) && echo "    $(MANOUT)/lfs-pkgusr-build.7"

clean:
	rm -rf __pycache__ *.pyc man-preview
	rm -rf /tmp/lfstest.* /tmp/lfstest-count.*
	@echo "clean.  (installed files are untouched -- use 'make uninstall')"
