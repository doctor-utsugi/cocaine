#!/usr/bin/env python3
"""Keeps the laptop awake for as long as this process runs.

Holds the idle-sleep and screen inhibitions (released by the session bus if the process
dies), sets PowerDevil's lid action to "do nothing" and turns the screen off and on with
the lid itself. On exit it puts the lid action back exactly as it was.
Run with --restore to undo what a killed instance left behind.
"""
import json
import os
import signal
import subprocess
import sys

from gi.repository import Gio, GLib

PROFILES = ("AC", "Battery", "LowBattery")
UNSET = "__cocaine_unset__"
BATTERY_FLOOR = 10
UPOWER_DISCHARGING = 2
STATE_DIR = os.path.join(os.environ.get("XDG_STATE_HOME", os.path.expanduser("~/.local/state")), "cocaine")
SAVED = os.path.join(STATE_DIR, "saved-lid-action.json")
REASON = "Cocaine is keeping the laptop awake"


def lid_args(profile):
    return ["--file", "powerdevilrc", "--group", profile, "--group", "SuspendAndShutdown", "--key", "LidAction"]


def reload_powerdevil():
    for method in ("reparseConfiguration", "refreshStatus"):
        subprocess.run(["busctl", "--user", "call", "org.kde.Solid.PowerManagement",
                        "/org/kde/Solid/PowerManagement", "org.kde.Solid.PowerManagement", method],
                       stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def restore():
    if not os.path.exists(SAVED):
        return
    with open(SAVED) as f:
        saved = json.load(f)
    for profile, value in saved.items():
        if value is None:
            subprocess.run(["kwriteconfig6", *lid_args(profile), "--delete"])
        else:
            subprocess.run(["kwriteconfig6", *lid_args(profile), value])
    reload_powerdevil()
    os.remove(SAVED)


def save_and_take_lid():
    saved = {}
    for profile in PROFILES:
        value = subprocess.run(["kreadconfig6", *lid_args(profile), "--default", UNSET],
                               capture_output=True, text=True).stdout.strip()
        saved[profile] = None if value == UNSET else value
    os.makedirs(STATE_DIR, exist_ok=True)
    with open(SAVED, "w") as f:
        json.dump(saved, f)
    for profile in PROFILES:
        subprocess.run(["kwriteconfig6", *lid_args(profile), "0"])
    reload_powerdevil()


def screen(on):
    subprocess.run(["kscreen-doctor", "--dpms", "on" if on else "off"],
                   stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)


def main():
    if "--restore" in sys.argv:
        restore()
        return

    restore()  # leftovers from an instance that was killed
    save_and_take_lid()

    session = Gio.bus_get_sync(Gio.BusType.SESSION)
    system = Gio.bus_get_sync(Gio.BusType.SYSTEM)
    for name, path in (("org.freedesktop.PowerManagement", "/org/freedesktop/PowerManagement/Inhibit"),
                       ("org.freedesktop.ScreenSaver", "/org/freedesktop/ScreenSaver")):
        interface = "org.freedesktop.PowerManagement.Inhibit" if "PowerManagement" in name else name
        session.call_sync(name, path, interface, "Inhibit", GLib.Variant("(ss)", ("Cocaine", REASON)),
                          None, Gio.DBusCallFlags.NONE, -1, None)

    upower = Gio.DBusProxy.new_sync(system, Gio.DBusProxyFlags.NONE, None, "org.freedesktop.UPower",
                                    "/org/freedesktop/UPower", "org.freedesktop.UPower", None)
    battery = Gio.DBusProxy.new_sync(system, Gio.DBusProxyFlags.NONE, None, "org.freedesktop.UPower",
                                     "/org/freedesktop/UPower/devices/DisplayDevice",
                                     "org.freedesktop.UPower.Device", None)
    loop = GLib.MainLoop()

    def lid_closed():
        value = upower.get_cached_property("LidIsClosed")
        return bool(value and value.unpack())

    def on_upower_changed(_proxy, changed, _invalidated):
        if "LidIsClosed" in changed.keys():
            screen(not lid_closed())

    def check_battery():
        state = battery.get_cached_property("State")
        level = battery.get_cached_property("Percentage")
        if state and level and state.unpack() == UPOWER_DISCHARGING and level.unpack() <= BATTERY_FLOOR:
            subprocess.run(["notify-send", "-a", "Cocaine", "-i", "battery-caution",
                            "Cocaine turned off", f"Battery at {level.unpack():.0f}%: the laptop can sleep again."])
            closed = lid_closed()
            stop()
            # The lid was closed while awake, so no new lid event will put it to sleep.
            if closed:
                subprocess.run(["systemctl", "suspend"])
            return False
        return True

    def stop(*_):
        screen(True)
        restore()
        loop.quit()
        return False

    upower.connect("g-properties-changed", on_upower_changed)
    GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGTERM, stop)
    GLib.unix_signal_add(GLib.PRIORITY_DEFAULT, signal.SIGINT, stop)
    if check_battery():
        GLib.timeout_add_seconds(30, check_battery)
        loop.run()


if __name__ == "__main__":
    main()
