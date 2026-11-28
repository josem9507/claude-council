#!/usr/bin/env bash
# Installs the council skill for Claude Code (macOS / Linux / Git Bash).
# Usage, from the repo folder:  bash install.sh
set -e
src="$(cd "$(dirname "$0")" && pwd)/skills/council"
dest="$HOME/.claude/skills/council"
mkdir -p "$dest"
cp -R "$src/." "$dest/"
chmod +x "$dest/ask.sh"
echo "Installed in $dest"
echo "Now check the council with:  bash ~/.claude/skills/council/ask.sh --check"
