# Cocaine

A Plasma 6 widget that keeps a laptop awake, toggled with one click. Like Amphetamine on
macOS, with no settings: it is on until you turn it off.

While it is on:

- The laptop never sleeps from being idle, and the screen never dims, turns off or locks.
- Closing the lid turns the screen off and nothing else: everything keeps running, and
  the screen comes back when the lid opens.
- If the battery drops to 10% while discharging, it turns itself off and lets the laptop
  sleep, so a closed laptop is not drained flat.

Turning it off gives back exactly what was there before.

- Moon: the laptop sleeps as usual.
- Open eye: it is kept awake.

The icons ship with the widget (`icons/`, installed into the hicolor theme), so they look
the same whatever icon theme is in use.

## How it works

Turning it on starts a user service, `cocaine.service`, running
`package/contents/code/cocaine-awake.py`. The service:

- takes the idle-sleep inhibition (`org.freedesktop.PowerManagement.Inhibit`) and the
  screen one (`org.freedesktop.ScreenSaver`). Both belong to the process, so they go
  away with it even if it is killed;
- saves the "When laptop lid closed" action of the AC, Battery and Low Battery profiles in
  `~/.local/state/cocaine/`, sets it to Do nothing, and turns the screen off and on itself
  when UPower reports the lid closing and opening. On KDE the lid is handled by PowerDevil,
  not logind, so no inhibition covers it;
- on stop, puts the lid actions back as they were (removing them if they were unset).

If the service is killed before it can clean up, the widget notices within five seconds
and puts the lid actions back.

## Install

```bash
./install.sh
```

Then add it to the panel, or to the system tray from its settings (Entries). It lists
itself under Hardware.

Upgrading the package removes it from the system tray for a moment, and Plasma may drop
the entry: add it again if it goes missing.

Needs Python 3 with PyGObject, `kscreen-doctor` (Wayland) and UPower.

## Command line

`package/contents/code/cocaine.sh status|on|off|toggle` does the same from a terminal and
prints `on` while the laptop is kept awake.

## License

MIT
