#!/usr/bin/env bash
# Copies the skills to ~/.claude/skills.
set -euo pipefail
src="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)/skills"
dst="$HOME/.claude/skills"
mkdir -p "$dst"
for s in "$src"/*/; do
  name="$(basename "$s")"
  mkdir -p "$dst/$name"
  cp "$s/SKILL.md" "$dst/$name/SKILL.md"
  echo "installed $name"
done
echo "Done. Restart Claude Code."
