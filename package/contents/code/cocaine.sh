#!/usr/bin/env bash
# Usage: cocaine.sh status|on|off|toggle. Prints "on" while the laptop is kept awake.
# "On" is a user service running cocaine-awake.py; stopping it gives everything back.
set -u
here=$(dirname "$(readlink -f "$0")")
unit=cocaine.service

active() { systemctl --user is-active --quiet "$unit"; }

start() {
    systemctl --user reset-failed "$unit" 2>/dev/null
    systemd-run --user --quiet --collect --unit="$unit" --description="Cocaine: keep the laptop awake" \
        python3 "$here/cocaine-awake.py"
}

case "${1:-status}" in
    on) active || start ;;
    off) systemctl --user stop "$unit" ;;
    toggle) if active; then systemctl --user stop "$unit"; else start; fi ;;
esac

if active; then
    echo on
else
    # A killed helper leaves the lid setting changed: put it back.
    python3 "$here/cocaine-awake.py" --restore
    echo off
fi
