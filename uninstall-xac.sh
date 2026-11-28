#!/usr/bin/env bash
# Remove the per-user XAC skin files and return KDE's color scheme to Breeze.
set -u
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
WARNINGS=0
for file in "$DATA_HOME/color-schemes/XAC.colors" "$DATA_HOME/color-schemes/XAC.colors.goldengate"; do
  if [[ -e "$file" ]]; then rm -f -- "$file" || { echo "WARN: could not remove $file" >&2; WARNINGS=$((WARNINGS+1)); }
fi
if [[ -d "$DATA_HOME/icons/XAC" ]]; then
  rm -rf -- "$DATA_HOME/icons/XAC" || { echo "WARN: could not remove XAC icon theme" >&2; WARNINGS=$((WARNINGS+1)); }
fi
if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
  plasma-apply-colorscheme Breeze || { echo "WARN: choose Breeze manually in System Settings" >&2; WARNINGS=$((WARNINGS+1)); }
elif command -v kwriteconfig6 >/dev/null 2>&1; then
  kwriteconfig6 --file "$CONFIG_HOME/kdeglobals" --group General --key ColorScheme Breeze || WARNINGS=$((WARNINGS+1))
elif command -v kwriteconfig5 >/dev/null 2>&1; then
  kwriteconfig5 --file "$CONFIG_HOME/kdeglobals" --group General --key ColorScheme Breeze || WARNINGS=$((WARNINGS+1))
else
  echo "WARN: KDE color-scheme utility unavailable; set Breeze manually" >&2
  WARNINGS=$((WARNINGS+1))
fi
echo "XAC user files removed; Breeze restore finished with $WARNINGS warning(s). Dock and SDDM changes, if made manually, must be reverted separately."
exit 0
