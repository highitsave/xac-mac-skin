#!/usr/bin/env bash
# Install the XAC neutral gray/blue desktop skin for the current user.
# Missing optional assets are reported but never abort the rest of installation.
set -u

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
DATA_HOME="${XDG_DATA_HOME:-$HOME/.local/share}"
CONFIG_HOME="${XDG_CONFIG_HOME:-$HOME/.config}"
WARNINGS=0

copy_if_present() {
  local src="$1" dst="$2"
  if [[ -f "$src" ]]; then
    mkdir -p "$(dirname -- "$dst")" || { echo "WARN: cannot create $(dirname -- "$dst")" >&2; WARNINGS=$((WARNINGS+1)); return 0; }
    cp -f -- "$src" "$dst" || { echo "WARN: could not install $src" >&2; WARNINGS=$((WARNINGS+1)); }
  else
    echo "WARN: optional asset missing: $src" >&2
    WARNINGS=$((WARNINGS+1))
  fi
}

# Always select the neutral XAC.colors palette; Golden Gate is deliberately opt-in.
copy_if_present "$ROOT/XAC.colors" "$DATA_HOME/color-schemes/XAC.colors"
if [[ -d "$ROOT/XAC-icons" ]]; then
  mkdir -p "$DATA_HOME/icons/XAC" || true
  cp -R "$ROOT/XAC-icons"/. "$DATA_HOME/icons/XAC/" 2>/dev/null || { echo "WARN: some icons could not be copied" >&2; WARNINGS=$((WARNINGS+1)); }
else
  echo "WARN: optional icon theme missing: $ROOT/XAC-icons" >&2
  WARNINGS=$((WARNINGS+1))
fi

# Apply XAC as the KDE color scheme when a supported utility is available.
if command -v plasma-apply-colorscheme >/dev/null 2>&1; then
  plasma-apply-colorscheme XAC || { echo "WARN: plasma-apply-colorscheme failed; set XAC in System Settings" >&2; WARNINGS=$((WARNINGS+1)); }
elif command -v kwriteconfig6 >/dev/null 2>&1; then
  kwriteconfig6 --file "$CONFIG_HOME/kdeglobals" --group General --key ColorScheme XAC || { echo "WARN: could not select XAC in kdeglobals" >&2; WARNINGS=$((WARNINGS+1)); }
elif command -v kwriteconfig5 >/dev/null 2>&1; then
  kwriteconfig5 --file "$CONFIG_HOME/kdeglobals" --group General --key ColorScheme XAC || { echo "WARN: could not select XAC in kdeglobals" >&2; WARNINGS=$((WARNINGS+1)); }
else
  echo "WARN: KDE color-scheme utility unavailable; XAC.colors was copied but not auto-selected" >&2
  WARNINGS=$((WARNINGS+1))
fi

if [[ -f "$ROOT/XAC-dock/xac-dock-layout.sh" ]]; then
  echo "Dock helper available: run $ROOT/XAC-dock/xac-dock-layout.sh to install its layout."
else
  echo "WARN: optional dock helper missing; skipping dock setup" >&2
  WARNINGS=$((WARNINGS+1))
fi
if [[ -d "$ROOT/XAC-sddm" ]]; then
  echo "SDDM theme assets found. Install the theme through your distribution's SDDM theme configuration."
else
  echo "WARN: optional SDDM assets missing; skipping SDDM setup" >&2
  WARNINGS=$((WARNINGS+1))
fi

echo "XAC neutral gray/blue palette installation finished with $WARNINGS warning(s). Golden Gate remains an optional separate preset."
exit 0
