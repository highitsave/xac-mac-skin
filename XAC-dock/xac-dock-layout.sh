#!/usr/bin/env bash
set -euo pipefail
cfg=${XDG_CONFIG_HOME:-$HOME/.config}/xac/dock.conf
mkdir -p "$(dirname "$cfg")"
[[ -f $cfg ]] || printf "position=bottom\nsize=48\nzoom=150\n" > "$cfg"
position=$(sed -n "s/^position=//p" "$cfg" | tail -1); size=$(sed -n "s/^size=//p" "$cfg" | tail -1); zoom=$(sed -n "s/^zoom=//p" "$cfg" | tail -1)
case $position in bottom|top|left|right) ;; *) echo Invalid-position >&2; exit 1;; esac
[[ $size =~ ^[0-9]+$ && $zoom =~ ^[0-9]+$ ]] && ((size>=16 && size<=128 && zoom>=100 && zoom<=200)) || { echo Invalid-size-or-zoom >&2; exit 1; }
schema=net.launchpad.plank.dock.settings:/net/launchpad/plank/docks/dock1/
gsettings set "$schema" position "$position"
gsettings set "$schema" icon-size "$size"
gsettings set "$schema" zoom-enabled true
gsettings set "$schema" zoom-percent "$zoom"
gsettings set "$schema" theme XAC
if ! pgrep -x plank >/dev/null; then nohup plank >/dev/null 2>&1 & fi
