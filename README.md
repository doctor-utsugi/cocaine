# Cocaine

A Plasma 6 widget that keeps a laptop awake, lid closed or not, toggled with one click.
Like Amphetamine on macOS.

On KDE, closing the lid is handled by PowerDevil, not by logind, so `systemd-inhibit`
does nothing there. The widget changes two settings in `powerdevilrc` for the AC, Battery
and Low Battery profiles and asks PowerDevil to reload them, so they apply at once:

- "When laptop lid closed": Turn off screen while awake, Sleep otherwise.
- "When inactive": Do nothing while awake. Turning it off removes the setting, so
  Plasma's default comes back.

The screen still dims and turns off when idle; only sleep is held off.

- Padlock with "zz": the laptop sleeps as usual, on lid close and when idle.
- Crossed out: it stays awake. Closing the lid only turns the screen off; everything
  keeps running and the screen comes back when the lid opens.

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
prints `on` when the laptop is kept awake.

## License

MIT
