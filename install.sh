#!/usr/bin/env bash
# Install or upgrade the plasmoid and its icons for the current user.
set -euo pipefail
cd "$(dirname "$0")"

# The icons go to hicolor, the fallback of every theme, under names no theme uses.
install -Dm644 -t "$HOME/.local/share/icons/hicolor/scalable/status" icons/cocaine-awake.svg icons/cocaine-asleep.svg

if kpackagetool6 -t Plasma/Applet -s io.github.doctorutsugi.cocaine >/dev/null 2>&1; then
    kpackagetool6 -t Plasma/Applet -u package
else
    kpackagetool6 -t Plasma/Applet -i package
fi
