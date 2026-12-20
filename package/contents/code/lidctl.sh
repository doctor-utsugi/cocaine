#!/usr/bin/env bash
# Usage: lidctl.sh status|on|off|toggle. Prints "on" when closing the lid keeps the laptop awake.
# LidAction in powerdevilrc: 0 = do nothing, 1 = sleep (PowerDevil's default).
set -u

get() {
    kreadconfig6 --file powerdevilrc --group AC --group SuspendAndShutdown --key LidAction --default 1
}

set_action() {
    for profile in AC Battery LowBattery; do
        kwriteconfig6 --file powerdevilrc --group "$profile" --group SuspendAndShutdown --key LidAction "$1"
    done
    busctl --user call org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement \
        org.kde.Solid.PowerManagement reparseConfiguration >/dev/null 2>&1
    busctl --user call org.kde.Solid.PowerManagement /org/kde/Solid/PowerManagement \
        org.kde.Solid.PowerManagement refreshStatus >/dev/null 2>&1
}

case "${1:-status}" in
    on) set_action 0 ;;
    off) set_action 1 ;;
    toggle) if [ "$(get)" = 0 ]; then set_action 1; else set_action 0; fi ;;
esac

if [ "$(get)" = 0 ]; then echo on; else echo off; fi
