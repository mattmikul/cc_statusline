#!/usr/bin/env bash
# Installer for cc_statusline: registers statusline.sh in ~/.claude/settings.json
set -euo pipefail

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
statusline="$script_dir/statusline.sh"
settings="$HOME/.claude/settings.json"

# --- Preflight checks ---
for cmd in jq curl python3; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    echo "error: '$cmd' is required but not found. Install it and re-run." >&2
    exit 1
  fi
done

if [ ! -f "$statusline" ]; then
  echo "error: statusline.sh not found next to install.sh ($statusline)" >&2
  exit 1
fi

chmod +x "$statusline"

if [ -f "$settings" ] && ! jq -e . "$settings" >/dev/null 2>&1; then
  echo "error: $settings exists but is not valid JSON. Fix it and re-run." >&2
  exit 1
fi

# --- Back up existing settings ---
if [ -f "$settings" ]; then
  backup="$settings.bak.$(date +%Y%m%d%H%M%S)"
  cp "$settings" "$backup"
  echo "Backed up existing settings to $backup"
else
  mkdir -p "$(dirname "$settings")"
  echo '{}' > "$settings"
fi

# --- Merge statusLine key, preserving everything else ---
tmp=$(mktemp)
jq --arg cmd "bash $statusline" \
  '.statusLine = {"type": "command", "command": $cmd}' \
  "$settings" > "$tmp" && mv "$tmp" "$settings"

echo "Installed. Added to $settings:"
jq '.statusLine' "$settings"
echo
echo "Done. The status line shows up right away; no restart needed."
