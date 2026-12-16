#!/bin/bash
# net-wifi.sh -- REPORT what is still missing to bring a wireless link up.
# AI-modified: Claude Opus 5.5 (1.14.579)
# Builds nothing, and writes nothing unless net-wifi.conf asks for it
# (WRITE=yes, COPY_WPA=yes, USB_RENAME=yes, DISABLE_MISSING=yes -- all off
# by default).  Every line names a file or a binary and says whether it is
# there.
#
# EXCEPT THREE REPAIRS, MADE WHATEVER WRITE SAYS (1.14.508).  Each one is a
# FAIL at every boot, and none touches a file of yours:
#   - the group a wpa config of yours names for its control socket
#     ("CTRL: Invalid group 'wpa_supplicant'": nothing starts without it)
#   - ifconfig.*.bak-* moved out of /etc/sysconfig (an older net-wifi's
#     backups; the network script brings them up like any profile)
#   - a profile THIS script wrote, for a card a profile of yours brings up
# As todos behind a check the stack had cached as done, they were shown
# once and never again -- and the new system booted with all three.
#
# This exists because "wifi does not come up" has five separate causes on a
# SysV system and the error from `ifup` names at most one of them: no DHCP
# client, no ifconfig.<iface> file, a file named for the wrong interface, no
# per-SSID wpa_supplicant config, or a SERVICE= that no installed service
# script implements.
#
# THE SERVICE NAMES ARE READ OFF THE DISK, not remembered.  Which variable
# the wpa service uses to chain to a DHCP client differs between bootscript
# releases, and guessing it is how you get a link with no address.
# TWO KINDS OF FINDING, AND ONLY ONE OF THEM IS THE STACK'S FAULT.
#
# This check stopped the whole stack at 8 of 9 because no
# /etc/sysconfig/ifconfig.wlan0 existed -- a file that holds the user's SSID
# and cannot be built by anything here.  A step must not fail for work it
# was never going to do:
#   warn  something the stack should have installed  -> exit 1
#   todo  something only you can write               -> printed, exit 0
fail=0
warn() { echo "!! $*"; fail=1; }
did() { echo "++ $*"; }
todo() { echo "-> $*"; todos=$((todos + 1)); }
note() { echo "#  $*"; }
todos=0

# ---- 0. the settings ------------------------------------------------------
CONF="${NET_WIFI_CONF:-/etc/pkgusr/stacks/net-wifi.conf}"
[ -r "$CONF" ] && . "$CONF"
: "${WRITE:=no}"; : "${PREFER:=}"; : "${COPY_WPA:=no}"
: "${METRIC_PREFERRED:=100}"; : "${METRIC_OTHER:=300}"
: "${USB_RENAME:=no}"; : "${USB_NAME:=wl-ext}"
# NOT AT BOOT unless asked (1.14.483): Wi-Fi is started by your own script
# (`ifup <iface>`).  A net-wifi.conf from before this setting has no line
# for it, and that must not switch Wi-Fi back on at boot.
: "${ONBOOT:=no}"
case "$ONBOOT" in yes|no) ;; *) note "ONBOOT=$ONBOOT in $CONF is neither yes nor no -- using no"; ONBOOT=no ;; esac
SYSCONF="${NET_WIFI_SYSCONF:-/etc/sysconfig}"
NETSYS="${NET_WIFI_SYSFS:-/sys/class/net}"
UDEVDIR="${NET_WIFI_UDEVDIR:-/etc/udev/rules.d}"
MARKER="# written by stacks/net-wifi.sh -- safe to delete, regenerated"
[ -r "$CONF" ] && note "settings: $CONF" || note "no $CONF -- reporting only"

# ---- 1. the binaries ------------------------------------------------------
for b in /sbin/wpa_supplicant /usr/sbin/wpa_supplicant; do
    [ -x "$b" ] && wpa="$b" && break
done
[ -n "${wpa:-}" ] || warn "no wpa_supplicant in /sbin or /usr/sbin"
command -v dhcpcd >/dev/null 2>&1 \
    || warn "no dhcpcd: a joined link will have no address (book: dhcpcd)"
command -v ip >/dev/null 2>&1 || command -v ifconfig >/dev/null 2>&1 \
    || warn "neither ip nor ifconfig is installed"

# ---- 1b. a stable name for the USB adapter --------------------------------
# Written before the interfaces are listed, because the name it gives is the
# one the rest of this script should be configuring.
_usb_rule="$UDEVDIR/80-wifi-$USB_NAME.rules"
case "$USB_RENAME" in yes|1|true)
    if [ -z "${USB_VENDOR:-}" ] || [ -z "${USB_PRODUCT:-}" ]; then
        warn "USB_RENAME=yes but USB_VENDOR/USB_PRODUCT are not set in $CONF"
    elif [ -e "$_usb_rule" ] && ! grep -qF "$MARKER" "$_usb_rule"; then
        note "$_usb_rule exists and is not ours -- left alone"
    else
        install -d "$UDEVDIR"
        cat > "$_usb_rule" <<RULE
$MARKER
# Name the $USB_VENDOR:$USB_PRODUCT wireless adapter "$USB_NAME" whatever port it
# is in.  Without this its name comes from its place on the bus (wlp7s0f4u2),
# which changes with the socket -- and /etc/sysconfig/ifconfig.<name> cannot
# follow that.
SUBSYSTEM=="net", ACTION=="add", ATTRS{idVendor}=="$USB_VENDOR", ATTRS{idProduct}=="$USB_PRODUCT", NAME="$USB_NAME"
RULE
        chmod 644 "$_usb_rule"
        did "wrote $_usb_rule  ($USB_VENDOR:$USB_PRODUCT -> $USB_NAME)"
        # IT DOES NOT APPLY TO AN INTERFACE THAT IS ALREADY THERE.  Renaming
        # happens when the device appears, so a plugged-in adapter keeps the
        # name it was given until it is unplugged or the machine reboots.
        if [ ! -e "$NETSYS/$USB_NAME" ] \
           && ls -1 "$NETSYS" 2>/dev/null | grep -q '^wl.*u[0-9]'; then
            note "   unplug the adapter and plug it back in to take the name"
            note "   (or reboot; udev renames a device when it APPEARS)"
        fi
    fi ;;
esac

# ---- 2. the interfaces the kernel actually has ----------------------------
# The name matters: ifconfig.<name> must match the interface, and predictable
# names (wlp3s0) are not the wlan0/wifi0 that examples use.
ifaces=""
for d in "$NETSYS"/*; do
    [ -e "$d/wireless" ] || [ -e "$d/phy80211" ] || continue
    ifaces="$ifaces $(basename "$d")"
done
if [ -z "$ifaces" ]; then
    todo "the kernel has no wireless interface at all"
    note "that is a driver or firmware problem, not a configuration one:"
    note "    lfs-kernel firmware --missing"
    exit 0
fi
note "wireless interface(s):$ifaces"

# ---- 3. the service scripts that exist ------------------------------------
svcdir="${NET_WIFI_SVCDIR:-/lib/services}"     # the tests point it elsewhere
# (an override is taken as it is: falling back to /usr/lib/services read the
#  machine's own wpa script into a test's tree -- 1.14.547)
[ -d "$svcdir" ] || [ -n "${NET_WIFI_SVCDIR:-}" ] || svcdir=/usr/lib/services
if [ -d "$svcdir" ]; then
    have_svc="$(ls -1 "$svcdir" 2>/dev/null | tr '\n' ' ')"
    note "services installed in $svcdir: $have_svc"
    case " $have_svc " in
        *" wpa "*) ;;
        *) warn "no '$svcdir/wpa' service: SERVICE=wpa cannot work"
           note "that script comes from blfs-bootscripts (services stack)" ;;
    esac
    case " $have_svc " in
        *" dhcpcd "*) ;;
        *) warn "no '$svcdir/dhcpcd' service: nothing will fetch an address"
           note "   the dhcpcd PACKAGE ships no service script -- it comes"
           note "   from blfs-bootscripts' install-service-dhcpcd target:"
           note "     packagemanager stack services --only blfs-bootscripts --run" ;;
    esac
    # WHERE THE SERVICE LOOKS FOR THE CONFIG -- ASK THE SCRIPT.
    #
    # This machine's boot said:
    #     wpa_supplicant configuration file
    #     /etc/sysconfig/wpa_supplicant-wlan0.conf not present   FAIL
    # ...while the file sat in /etc/sysconfig/wpa_supplicant/ -- the
    # SUBDIRECTORY, which is where other bootscript releases keep it.  So
    # wpa_supplicant never started, the card never associated, and dhcpcd
    # had nothing to ask for an address on.  Two directories, one word
    # apart, and no output anywhere said which one this machine reads.
    # The service script names it; read it rather than remember it.
    if [ -r "$svcdir/wpa" ]; then
        # ...ALL OF IT.  The script says
        #     CFGFILE=/etc/sysconfig/wpa_supplicant-${IFCONFIG##*.}.conf
        # and '#' and '*' were not in the pattern: it matched nothing, and
        # every check below looked in the subdirectory (1.14.503).
        _wpa_pat="$(grep -ohE '/[A-Za-z0-9_./${}#*%-]*wpa_supplicant[A-Za-z0-9_.${}#*%-]*\.conf' \
                    "$svcdir/wpa" 2>/dev/null | head -n1)"
        if [ -n "$_wpa_pat" ]; then
            WPA_DIR="$(dirname "$_wpa_pat")"
            # NET_WIFI_SYSCONF overrides /etc/sysconfig (the tests use it);
            # a path read out of the service script has to follow it too.
            case "$WPA_DIR" in
                /etc/sysconfig*) WPA_DIR="$SYSCONF${WPA_DIR#/etc/sysconfig}" ;;
            esac
            note "the wpa service reads: $_wpa_pat"
            note "   -> $WPA_DIR/wpa_supplicant-<iface>.conf"
        fi
    fi
    # which variable the wpa service reads to chain onward -- from the script
    if [ -r "$svcdir/wpa" ]; then
        chain="$(grep -oE '\$\{?[A-Z_]*SERVICE[A-Z_]*' "$svcdir/wpa" \
                 | tr -d '${' | sort -u | grep -v '^SERVICE$' | tr '\n' ' ')"
        [ -n "$chain" ] \
            && note "the wpa service hands off using: $chain" \
            || note "the wpa service names no hand-off variable; it may start"
        [ -n "$chain" ] || note "dhcpcd itself, or expect a second ifconfig file"
    fi
else
    warn "no $svcdir: blfs-bootscripts is not installed"
fi

# A SECOND ADAPTER JOINS THE SAME NETWORKS.
#
# The wpa service reads wpa_supplicant-<iface>.conf, so a new interface has
# nothing to join with even though this machine has known the SSID and the
# key for months.  Copying your own file is the whole job; it is said out
# loud every time, because a key is being duplicated.
# The directory the SERVICE reads, when it told us; otherwise the one this
# script has always assumed.
_wpadir="${WPA_DIR:-$SYSCONF/wpa_supplicant}"
# WHAT A CONFIG JOINS WITH: a passphrase, an open network -- or EAP
# (eduroam: key_mgmt=WPA-EAP, eap=PEAP, identity, password), which has no
# psk and was called "nothing to join with" (1.14.502)
_JOINS='psk|key_mgmt=(NONE|WPA-EAP|IEEE8021X)|^[[:space:]]*eap='

# ---- 3b. which file brings up which card ----------------------------------
# A FILE'S NAME IS A PROFILE, ITS IFACE= IS THE CARD (1.14.502).  The new
# system's first boot:
#     Bringing up the wlp194s0 interface... OK
#     Starting wpa_supplicant on the wlp194s0 interface...FAIL
#     Bringing up the wlp194s0 interface... OK
#     wpa_supplicant configuration file .../wpa_supplicant-wlp194s0.conf
#     not present  FAIL
# The user's ifconfig.wlan0 is a PROFILE: IFACE="wlp194s0" in it, and
# `ifup wlan0` runs the wpa service with IFCONFIG=.../ifconfig.wlan0, which
# reads wpa_supplicant-wlan0.conf.  This script knew interfaces only: it
# wrote ifconfig.wlp194s0 beside it (the card came up twice, the second
# time without a config), and would have called wlan0 "an interface this
# kernel does not have".  So: the card a file brings up is its IFACE=, and
# the config it needs is named after the file -- or after the card, if the
# installed wpa service reads ${IFACE} instead.
_wpa_by_profile=yes
case "${_wpa_pat:-}" in
    *IFCONFIG*) ;;
    *IFACE*)    _wpa_by_profile=no ;;
esac
_iface_of() {      # the card an ifconfig file brings up: its IFACE=, else its name
    _v="$(sed -n 's/^[[:space:]]*IFACE=["'"'"']\{0,1\}\([^"'"'"' ]*\).*/\1/p' "$1" 2>/dev/null | tail -n1)"
    if [ -n "$_v" ]; then echo "$_v"; else basename "$1" | sed 's/^ifconfig\.//'; fi
}
_user_profiles_for() {   # $1 = card: YOUR files (not this script's) that bring it up
    for _uf in "$SYSCONF"/ifconfig.*; do
        [ -f "$_uf" ] || continue
        case "$_uf" in *.bak-*) continue ;; esac
        grep -qF "$MARKER" "$_uf" 2>/dev/null && continue
        [ "$(_iface_of "$_uf")" = "$1" ] && basename "$_uf" | sed 's/^ifconfig\.//'
    done
}
_wpa_conf_for() {  # $1 = profile, $2 = card: the config the wpa service reads
    if [ "$_wpa_by_profile" = yes ]; then echo "$_wpadir/wpa_supplicant-$1.conf"
    else echo "$_wpadir/wpa_supplicant-$2.conf"; fi
}
case "$COPY_WPA" in yes|1|true)
    for i in $ifaces; do
        # a card YOUR profile brings up reads that profile's config
        [ -n "$(_user_profiles_for "$i")" ] && continue
        _dst="$_wpadir/wpa_supplicant-$i.conf"
        [ -e "$_dst" ] && continue
        _srcconf=""
        # A CONFIG IN THE OTHER DIRECTORY IS STILL YOUR CONFIG.  The two
        # layouts -- /etc/sysconfig/wpa_supplicant-<iface>.conf and
        # /etc/sysconfig/wpa_supplicant/wpa_supplicant-<iface>.conf -- have
        # both been right at some point, and a machine can easily have the
        # file in the one its service does not read.
        for _c in "$_wpadir"/wpa_supplicant-*.conf \
                  "$SYSCONF"/wpa_supplicant-*.conf \
                  "$SYSCONF"/wpa_supplicant/wpa_supplicant-*.conf; do
            [ -r "$_c" ] || continue
            case "$(basename "$_c")" in *__*__*|*example*|*template*|*sample*) continue ;; esac
            grep -qE "$_JOINS" "$_c" 2>/dev/null || continue
            _srcconf="$_c"; break
        done
        [ -n "$_srcconf" ] || continue
        install -d -m 755 "$_wpadir"
        cp "$_srcconf" "$_dst" && chmod 600 "$_dst" \
            && did "copied $(basename "$_srcconf") -> $(basename "$_dst") (chmod 600; it holds your key)"
    done ;;
esac

# ---- 4. the per-interface configuration -----------------------------------
# A BACKUP NEXT TO THE PROFILES IS A PROFILE (1.14.502).  At boot the
# network script brings up every /etc/sysconfig/ifconfig.* -- this one's
# own ifconfig.<iface>.bak-<date> included, with the ONBOOT it had before
# the change.  Backups go to a directory the boot script does not read.
_BAKDIR="$SYSCONF/.net-wifi-backup"
_backup() { install -d -m 700 "$_BAKDIR" && cp -p "$1" "$_BAKDIR/$(basename "$1").$(date +%Y%m%d-%H%M%S)"; }
for _b in "$SYSCONF"/ifconfig.*.bak-*; do
    [ -f "$_b" ] || continue
    # a repair: whatever WRITE says (1.14.508)
    if install -d -m 700 "$_BAKDIR" 2>/dev/null && mv "$_b" "$_BAKDIR/" 2>/dev/null; then
        did "moved $(basename "$_b") to $_BAKDIR -- at boot it was a profile like any other"
    else
        todo "$_b: the network script brings it up at boot like any ifconfig.* -- move it out of $SYSCONF"
    fi
done
for i in $ifaces; do
    f="$SYSCONF/ifconfig.$i"
    _prof="$i"
    _mine="$(_user_profiles_for "$i" | tr '\n' ' ')"; _mine="${_mine% }"
    if [ -n "$_mine" ]; then
        # YOUR PROFILE BRINGS THIS CARD UP; one of ours beside it brings it
        # up a second time at boot, without a config
        if [ -f "$f" ] && grep -qF "$MARKER" "$f" 2>/dev/null; then
            # a repair: whatever WRITE says (1.14.508)
            if install -d -m 700 "$_BAKDIR" 2>/dev/null \
               && mv "$f" "$_BAKDIR/$(basename "$f").$(date +%Y%m%d-%H%M%S)" 2>/dev/null; then
                did "retired $f (written here): your ifconfig.${_mine%% *} brings up $i already"
            else
                todo "$f (written here) and your ifconfig.${_mine%% *} both bring up $i -- delete $f"
            fi
        fi
        note "$i is brought up by your profile(s): $_mine"
        # THE PROFILE THAT HAS ITS CONFIG is the one checked below; with
        # two of yours for one card, each starts a wpa_supplicant at boot,
        # and one without a config is a FAIL every time (1.14.508).
        _prof="${_mine%% *}"
        for _mp in $_mine; do
            [ -r "$(_wpa_conf_for "$_mp" "$i")" ] && { _prof="$_mp"; break; }
        done
        for _mp in $_mine; do
            [ "$_mp" = "$_prof" ] && continue
            grep -qE '^[[:space:]]*ONBOOT=.?yes' "$SYSCONF/ifconfig.$_mp" 2>/dev/null || continue
            grep -qE '^[[:space:]]*SERVICE=.?wpa' "$SYSCONF/ifconfig.$_mp" 2>/dev/null || continue
            [ -r "$(_wpa_conf_for "$_mp" "$i")" ] && continue
            todo "ifconfig.$_mp brings up $i too, and $(_wpa_conf_for "$_mp" "$i") does not exist --"
            note "   a FAIL at every boot (ifconfig.$_prof does it).  One profile per card:"
            note "     install -d -m 700 $_BAKDIR && mv $SYSCONF/ifconfig.$_mp $_BAKDIR/"
        done
        f="$SYSCONF/ifconfig.$_prof"
    fi
    # WHICH INTERFACE WINS.  The first PREFER pattern that matches something
    # this machine has gets the low metric; everything else gets the high
    # one, so an external antenna takes over while it is plugged in and the
    # card inside carries on when it is not.
    _metric="$METRIC_OTHER"
    for _p in $PREFER; do
        _hit=""
        for _c in $ifaces; do
            case "$_c" in $_p) _hit="$_c"; break ;; esac
        done
        [ -n "$_hit" ] || continue
        [ "$_hit" = "$i" ] && _metric="$METRIC_PREFERRED"
        break
    done
    if [ -z "$_mine" ] && [ ! -r "$f" ] && [ "$WRITE" = yes ]; then
        _chain_var="$(printf '%s' "${chain:-WPA_SERVICE}" | awk '{print $1}')"
        install -d "$SYSCONF"
        cat > "$f" <<IFCFG
$MARKER
# $i -- what ifup reads.  No SSID and no key are in here; those live in
# $SYSCONF/wpa_supplicant/wpa_supplicant-$i.conf, which nothing writes for
# you.  -m <metric> decides which link the machine prefers when two are up:
# the lower number wins.  ONBOOT follows net-wifi.conf; no: \`ifup $i\`.
ONBOOT="$ONBOOT"
IFACE="$i"
SERVICE="wpa"
${_chain_var:-WPA_SERVICE}="dhcpcd"
DHCP_START="-b -m $_metric"
DHCP_STOP="-k"
IFCFG
        chmod 644 "$f"
        did "wrote $f  (route metric $_metric$([ "$_metric" = "$METRIC_PREFERRED" ] && echo " -- preferred"))"
    fi
    if [ ! -r "$f" ]; then
        todo "write $f -- ifup $i has nothing to read"
        note "   or let this step do it:  WRITE=yes in $CONF"
        # THIS FILE HOLDS NO SECRET.  Only the wpa_supplicant conf does, so
        # there is no reason to make the reader work out the syntax: print
        # the file, with the interface that exists and the hand-off variable
        # this machine's wpa service actually reads.
        _chain_var="$(printf '%s' "${chain:-WPA_SERVICE}" | awk '{print $1}')"
        note "   it has no SSID and no key in it -- this is the whole file:"
        echo "       cat > $f << \"EOF\""
        echo "       ONBOOT=\"$ONBOOT\""
        echo "       IFACE=\"$i\""
        echo "       SERVICE=\"wpa\""
        echo "       ${_chain_var:-WPA_SERVICE}=\"dhcpcd\""
        echo "       DHCP_START=\"-b\""
        echo "       DHCP_STOP=\"-k\""
        echo "       EOF"
        note "a file for a DIFFERENT interface will not do; these exist:"
        # the || never fired: the pipeline's status was sed's, not ls's, so an
        # empty listing printed nothing at all where it mattered most
        others="$(ls -1 /etc/sysconfig/ifconfig.* 2>/dev/null)"
        if [ -n "$others" ]; then
            printf '%s\n' "$others" | sed 's/^/#    /'
        else
            note "   (none at all)"
        fi
        continue
    fi
    # SERVICE must name a script that is installed
    for s in $(sed -n 's/^[[:space:]]*[A-Z_]*SERVICE[A-Z_]*=["'"'"']\{0,1\}\([a-z0-9-]*\).*/\1/p' "$f"); do
        [ -n "$s" ] || continue
        [ -x "$svcdir/$s" ] \
            && note "$f: SERVICE $s -> $svcdir/$s" \
            || warn "$f names service '$s', which is not in $svcdir"   # ours
    done
    # ONBOOT: a file this step wrote follows the setting; yours is reported
    if grep -qE '^[[:space:]]*ONBOOT=.?yes' "$f"; then _ob=yes; else _ob=no; fi
    if [ "$_ob" != "$ONBOOT" ] && grep -qF "$MARKER" "$f" 2>/dev/null && [ "$WRITE" = yes ]; then
        _backup "$f"
        if grep -qE '^[[:space:]]*ONBOOT=' "$f"; then
            sed -i "s/^[[:space:]]*ONBOOT=.*/ONBOOT=\"$ONBOOT\"/" "$f"
        else
            printf 'ONBOOT="%s"\n' "$ONBOOT" >> "$f"
        fi
        did "$f: ONBOOT=$ONBOOT, as $CONF says"
        _ob="$ONBOOT"
    elif [ "$_ob" != "$ONBOOT" ]; then
        note "$f: ONBOOT=$_ob, net-wifi.conf says $ONBOOT -- your file, left alone"
        [ "$ONBOOT" = no ] && note "   off at boot too:  sed -i 's/^ONBOOT=.*/ONBOOT=\"no\"/' '$f'"
    fi
    [ -n "${_first_prof:-}" ] || _first_prof="$_prof"
    if [ "$_ob" = no ]; then
        note "$f: not up at boot -- start it with:  ifup $_prof"
    fi
    # THE HAND-OFF IS OPTIONAL, AND WITHOUT IT THERE IS NO ADDRESS.
    # services/wpa runs the next service only `if [ -n "${WPA_SERVICE}" ]`.
    # A file with SERVICE="wpa" alone associates perfectly and never starts
    # dhcpcd -- a connected radio with no address, and nothing in the boot
    # log says why, because nothing failed.
    _hv="$(printf '%s' "${chain:-WPA_SERVICE}" | awk '{print $1}')"
    if grep -qE '^[[:space:]]*SERVICE=.?wpa' "$f" \
       && ! grep -qE "^[[:space:]]*${_hv}=.?[a-z]" "$f"; then
        todo "$f: SERVICE=wpa with no $_hv -- it associates and never asks"
        note "   for an address.  Add these two lines to it:"
        note "     $_hv=\"dhcpcd\""
        note "     DHCP_START=\"-b\""
    fi
    # THE CONFIG THE SERVICE WILL LOOK FOR, FOR THIS INTERFACE.
    if grep -qE '^[[:space:]]*SERVICE=.?wpa' "$f"; then
        _need="$(_wpa_conf_for "$_prof" "$i")"
        if [ -r "$_need" ]; then
            note "$f: wpa config $_need"
        else
            todo "no $_need -- at boot this reads:"
            note "     wpa_supplicant configuration file ... not present  FAIL"
            note "   and nothing associates, so dhcpcd has no link to ask on."
            _other="$(ls -1 "$SYSCONF"/wpa_supplicant-*.conf \
                            "$SYSCONF"/wpa_supplicant/wpa_supplicant-*.conf \
                            2>/dev/null | head -n1)"
            [ -n "$_other" ] \
                && note "   you have one for another interface: $_other" \
                && note "   cp '$_other' '$_need' && chmod 600 \$_" \
                || note "   wpa_passphrase '<SSID>' '<key>' > $_need"
        fi
    fi
    # dhcpcd IN THE FOREGROUND MISSES ITS OWN LINK.  A wireless interface
    # is up before it is associated; a dhcpcd without -b waits for a lease
    # that cannot arrive yet and the boot line says FAIL.  -b puts it in
    # the background, where it keeps trying and succeeds a second later.
    if grep -qE '^[[:space:]]*DHCP_START=' "$f" \
       && ! grep -qE '^[[:space:]]*DHCP_START=.*-b' "$f"; then
        todo "$f: DHCP_START has no -b, so dhcpcd waits for a lease it cannot"
        note "   have yet -- that is the 'Starting dhcpcd ... FAIL' at boot."
        note "   sed -i 's/^DHCP_START=.*/DHCP_START=\"-b\"/' '$f'"
    fi
    # OURS, AND NOW WRONG.  A file this step wrote may carry yesterday's
    # metric after PREFER changed; one of yours is never touched.
    if grep -qF "$MARKER" "$f" 2>/dev/null \
       && ! grep -qE "^DHCP_START=.*-m $_metric([^0-9]|$)" "$f"; then
        if [ "$WRITE" = yes ]; then
            _backup "$f"
            sed -i "s/^DHCP_START=.*/DHCP_START=\"-b -m $_metric\"/" "$f"
            did "$f: route metric is now $_metric"
        else
            todo "$f says another metric than PREFER does ($_metric)"
        fi
    fi
done

# A CONFIG FOR AN INTERFACE THAT IS NOT HERE.  After a rename (or a card
# taken out) its ifconfig file stays, and ifup at boot fails on a name the
# kernel does not have.  Named, never deleted: it may be the adapter you
# unplugged this morning.
for f in "$SYSCONF"/ifconfig.*; do
    [ -f "$f" ] || continue
    case "$f" in *.bak-*) continue ;; esac
    _n="$(_iface_of "$f")"     # the card, not the file's name (a profile)
    [ -e "$NETSYS/$_n" ] && continue
    grep -qE '^[[:space:]]*ONBOOT=.?yes' "$f" 2>/dev/null || continue
    # AT BOOT THIS IS A RED LINE ON THE SCREEN.
    #     Bringing up the eth0 interface... Interface eth0 doesn't exist. FAIL
    # The file is for a card that was taken out, an interface that was
    # renamed, or an adapter that is simply not plugged in right now -- so
    # it is never deleted here.  ONBOOT=no stops the boot from trying.
    if [ "${DISABLE_MISSING:-no}" = yes ]; then
        _backup "$f"
        sed -i 's/^[[:space:]]*ONBOOT=.*/ONBOOT="no"/' "$f"
        did "$f: $_n is not here -- ONBOOT=no (it was failing at every boot)"
        note "   bring it up by hand when it is:  ifup $_n"
    else
        todo "$f names $_n, which this kernel does not have -- it FAILS at boot"
        note "   removable, renamed, or gone?  Either delete the file, or:"
        note "     sed -i 's/^ONBOOT=.*/ONBOOT=\"no\"/' '$f'"
        note "   (DISABLE_MISSING=yes in $CONF does that for every one of them)"
    fi
done

# ---- 4b. the firewall: userspace and kernel must agree --------------------
# A legacy iptables binary on an nft-only kernel fails on every rule with
# "Module ip_tables not found", and an nft binary on a legacy-only kernel
# fails the other way.  Both halves are checkable, so check both rather than
# leaving it to the first boot that needs a rule.
if command -v iptables >/dev/null 2>&1; then
    _ipt="$(iptables --version 2>/dev/null)"
    case "$_ipt" in
        *nf_tables*) _ipt_kind=nft ;;
        *legacy*)    _ipt_kind=legacy ;;
        *)           _ipt_kind=unknown ;;
    esac
    note "iptables: $_ipt  -> $_ipt_kind"
    # WHAT THE KERNEL THIS SYSTEM BOOTS OFFERS -- its config, not the
    # running one (1.14.579).  In the chroot the running kernel is the
    # host's, and a built-in nf_tables (=y) has no module and no
    # /proc/net/nf_tables: "kernel with no nf_tables" for a config that has
    # it.  The config lfs-kernel installed (its ESP, kernel.local first),
    # else /boot's, else the running one's; the module scan last.
    _k_nft=no; _k_legacy=no; _kcf=""
    _kesp="$(sed -n 's/^ESP=["'"'"']*\([^"'"'"']*\).*/\1/p' \
             "${PKGUSR_ETC:-/etc/pkgusr}/kernel.local" "${PKGUSR_ETC:-/etc/pkgusr}/kernel.conf" 2>/dev/null | head -n1)"
    for _c in $(ls -t ${_kesp:+"$_kesp"/config-*} /boot/config-* 2>/dev/null) /proc/config.gz; do
        [ -r "$_c" ] && { _kcf="$_c"; break; }
    done
    if [ -n "$_kcf" ]; then
        _kct="$(case "$_kcf" in *.gz) zcat "$_kcf" ;; *) cat "$_kcf" ;; esac 2>/dev/null)"
        printf '%s\n' "$_kct" | grep -qE '^CONFIG_NF_TABLES=[ym]$' && _k_nft=yes
        printf '%s\n' "$_kct" | grep -qE '^CONFIG_IP_NF_IPTABLES=[ym]$' && _k_legacy=yes
        note "kernel config: $_kcf"
    else
    { [ -e /proc/net/nf_tables ]       || grep -qw nf_tables /proc/modules 2>/dev/null       || [ -e "/lib/modules/$(uname -r)/kernel/net/netfilter/nf_tables.ko" ]       || [ -e "/lib/modules/$(uname -r)/kernel/net/netfilter/nf_tables.ko.xz" ]; }         && _k_nft=yes
    { grep -qw ip_tables /proc/modules 2>/dev/null       || [ -e "/lib/modules/$(uname -r)/kernel/net/ipv4/netfilter/ip_tables.ko" ]       || [ -e "/lib/modules/$(uname -r)/kernel/net/ipv4/netfilter/ip_tables.ko.xz" ]       || [ -d /proc/net/ip_tables_names ]       || [ -e /proc/net/ip_tables_names ]; }         && _k_legacy=yes
    fi
    note "kernel: nf_tables=$_k_nft  ip_tables(legacy)=$_k_legacy"
    if [ "$_ipt_kind" = legacy ] && [ "$_k_legacy" = no ]; then
        warn "a LEGACY iptables on a kernel with no ip_tables: every rule will fail"
        note "   rebuild it against nftables -- machine.conf already asks for it:"
        note "     [iptables]"
        note "     configure_args = --enable-nftables"
        note "     packagemanager update iptables --reinstall --regenerate --run --yes"
    elif [ "$_ipt_kind" = nft ] && [ "$_k_nft" = no ]; then
        warn "an nft iptables on a kernel with no nf_tables: every rule will fail"
        note "   the kernel needs nf_tables -- one name, then a kernel build:"
        note "     lfs-kernel enable nftables && lfs-kernel --run"
        note "   (or build iptables legacy-only by dropping --enable-nftables)"
    elif [ "$_ipt_kind" = unknown ]; then
        todo "cannot tell which iptables this is: $_ipt"
    else
        note "iptables and the kernel agree"
    fi
fi
echo

# ---- 5. the wpa_supplicant configuration ----------------------------------
found_conf=""
for c in "$_wpadir"/wpa_supplicant-*.conf \
         "$SYSCONF"/wpa_supplicant-*.conf \
         "$SYSCONF"/wpa_supplicant/wpa_supplicant-*.conf \
         /etc/wpa_supplicant/wpa_supplicant*.conf /etc/wpa_supplicant.conf; do
    [ -r "$c" ] || continue
    case " $found_conf " in *" $c "*) continue ;; esac   # _wpadir is often the same directory
    found_conf="$found_conf $c"
done
if [ -z "$found_conf" ]; then
    todo "write a wpa_supplicant configuration: there is no SSID to join"
    note "    wpa_passphrase '<SSID>' '<passphrase>' \\"
    note "      > /etc/sysconfig/wpa_supplicant/wpa_supplicant-<iface>.conf"
    note "    chmod 600 that file"
else
    for c in $found_conf; do
        # A PLACEHOLDER NAME IS A TEMPLATE.  wpa_supplicant-__wifi0__.conf is
        # something's example, not a network you configured, and reporting it
        # as a broken config sends you to fix a file you should copy.
        case "$(basename "$c")" in
            *__*__*|*example*|*template*|*sample*)
                note "template: $c (copy it to wpa_supplicant-<iface>.conf)"
                continue ;;
        esac
        # THE GROUP THE CONTROL SOCKET GOES TO (1.14.502).  A config carried
        # from another machine says ctrl_interface=... GROUP=wpa_supplicant;
        # this one has no such group, and wpa_supplicant does not start:
        #     CTRL: Invalid group 'wpa_supplicant'
        #     Failed to initialize control interface
        _g="$(sed -n -e 's/^[[:space:]]*ctrl_interface=.*GROUP=\([A-Za-z0-9_.-]*\).*/\1/p' \
                     -e 's/^[[:space:]]*ctrl_interface_group=\([A-Za-z0-9_.-]*\).*/\1/p' "$c" 2>/dev/null | head -n1)"
        if [ -n "$_g" ] && ! getent group "$_g" >/dev/null 2>&1; then
            case " ${_groups_made:-} " in
                *" $_g "*) ;;
                # a repair: whatever WRITE says (1.14.508)
                *) if groupadd -r "$_g" 2>/dev/null; then
                       did "made the group $_g: $(basename "$c") gives wpa_supplicant's control socket to it"
                       note "   (wpa_supplicant would not start without it; wpa_cli for you:  usermod -a -G $_g <you>)"
                       _groups_made="${_groups_made:-} $_g"
                   else
                       todo "$(basename "$c") names the group $_g, which does not exist -- wpa_supplicant"
                       note "   stops with \"CTRL: Invalid group '$_g'\".   groupadd -r $_g"
                   fi ;;
            esac
        fi
        if grep -qE "$_JOINS" "$c" 2>/dev/null; then
            note "config: $c"
            # only a file that HOLDS a key can leak one.  Saying both "has no
            # psk" and "holds a key" about the same file, two lines apart, is
            # a contradiction the reader has to resolve.
            case "$(stat -c %a "$c" 2>/dev/null)" in
                *[4567]) todo "chmod 600 $c -- it holds a key and is world-readable" ;;
            esac
        else
            todo "$c has no psk, no EAP and no key_mgmt=NONE: nothing to join with"
        fi
    done
fi

echo
if [ "$fail" != 0 ]; then
    echo "# the !! lines are this stack's to fix -- it stops here so they do"
    echo "# not get lost in the next package's output"
elif [ "$todos" -gt 0 ]; then
    echo "# $todos thing(s) left.  The interface file above has no secret in"
    echo "# it -- paste it as shown.  Only the wpa_supplicant config holds a"
    echo "# key, which is why nothing here writes that one for you."
    echo "# The stack is otherwise complete."
else
    echo "# wireless: the pieces are all in place; bring it up with"
    echo "#     ifup ${_first_prof:-$(set -- $ifaces; echo "$1")}"
    if [ -n "$PREFER" ]; then
        for _p in $PREFER; do
            for _c in $ifaces; do
                case "$_c" in $_p)
                    echo "#   preferred while it is there: $_c (metric $METRIC_PREFERRED)"
                    break 2 ;;
                esac
            done
        done
    fi
fi
# -> lines do not fail the step; !! lines do
exit $fail
