#!/bin/bash
# Installs claude-usage-bar as the Claude Code status line.
set -euo pipefail

REPO_RAW="https://raw.githubusercontent.com/byblinder/claude-usage-bar/main"
DEST="$HOME/.claude/claude-usage-bar.sh"
SETTINGS="$HOME/.claude/settings.json"

command -v jq >/dev/null || { echo "Error: jq is required (brew install jq / apt install jq)" >&2; exit 1; }

mkdir -p "$HOME/.claude"
src="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" 2>/dev/null && pwd)/statusline.sh"
if [ -f "$src" ]; then
  cp "$src" "$DEST"
else
  curl -fsSL "$REPO_RAW/statusline.sh" -o "$DEST"
fi
chmod +x "$DEST"

[ -f "$SETTINGS" ] || echo '{}' > "$SETTINGS"
cp "$SETTINGS" "$SETTINGS.bak"
tmp=$(mktemp)
jq '.statusLine = {"type": "command", "command": "bash ~/.claude/claude-usage-bar.sh"}' "$SETTINGS" > "$tmp"
mv "$tmp" "$SETTINGS"

echo "Installed: $DEST"
echo "settings.json updated (backup: $SETTINGS.bak). Restart Claude Code."
