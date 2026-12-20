# Cocaine

A Plasma 6 widget that keeps a laptop awake with the lid closed, toggled with one click.
Like Amphetamine on macOS, but for the lid.

On KDE, closing the lid is handled by PowerDevil, not by logind, so `systemd-inhibit`
does nothing there. The widget changes the "When laptop lid closed" action in
`powerdevilrc` for the AC, Battery and Low Battery profiles (Turn off screen or Sleep)
and asks PowerDevil to reload it, so it applies at once.

- Padlock with "zz": closing the lid puts the laptop to sleep.
- Crossed out: closing the lid only turns the screen off; everything keeps running and
  the screen comes back when the lid opens.

A change made in System Settings → Power Management shows up in the widget within five
seconds.

## Install

```bash
./install.sh
```

Then add it to the panel, or to the system tray from its settings (Entries). It lists
itself under Hardware.

Upgrading the package removes it from the system tray for a moment, and Plasma may drop
the entry: add it again if it goes missing.

## Command line

`package/contents/code/lidctl.sh status|on|off|toggle` does the same from a terminal and
prints `on` when the lid keeps the laptop awake.

## License

MIT
