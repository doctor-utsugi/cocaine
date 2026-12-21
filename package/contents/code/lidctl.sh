#!/usr/bin/env bash
# Usage: lidctl.sh status|on|off|toggle. Prints "on" when the laptop is kept awake.
# On: lid close only turns the screen off (LidAction 64) and idle never sleeps (AutoSuspendAction 0).
# Off: lid close sleeps (LidAction 1) and idle sleep goes back to PowerDevil's default.
set -u

get() {
    kreadconfig6 --file powerdevilrc --group AC --group SuspendAndShutdown --key LidAction --default 1
}

set_awake() {
    for profile in AC Battery LowBattery; do
        local group=(--file powerdevilrc --group "$profile" --group SuspendAndShutdown)
        if [ "$1" = on ]; then
            kwriteconfig6 "${group[@]}" --key LidAction 64
            kwriteconfig6 "${group[@]}" --key AutoSuspendAction 0
        else
            kwriteconfig6 "${group[@]}" --key LidAction 1
            kwriteconfig6 "${group[@]}" --key AutoSuspendAction --delete
        fi
    done
    busctl --user call org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement \
        org.kde.Solid.PowerManagement reparseConfiguration >/dev/null 2>&1
    busctl --user call org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement \
        org.kde.Solid.PowerManagement refreshStatus >/dev/null 2>&1
}

case "${1:-status}" in
    on) set_awake on ;;
    off) set_awake off ;;
    toggle) if [ "$(get)" = 1 ]; then set_awake on; else set_awake off; fi ;;
esac

if [ "$(get)" = 1 ]; then echo off; else echo on; fi
