#!/usr/bin/env bash
set -eu

A="$(cd "$(dirname "$0")" && pwd)"

link() { # link <source> <target>
  local src="$1" dst="$2"
  mkdir -p "$(dirname "$dst")"
  if [[ -e "$dst" && ! -L "$dst" ]]; then
    echo "skip  $dst"
    return
  fi
  ln -sfn "$src" "$dst"
  echo "link  $dst -> $src"
}

link "$A/AGENTS.md" ~/.claude/CLAUDE.md
link "$A/AGENTS.md" ~/.codex/AGENTS.md
link "$A/AGENTS.md" ~/.pi/agent/AGENTS.md

for s in "$A"/skills/*/; do
  s="${s%/}"
  link "$s" ~/.agents/skills/"$(basename "$s")"
  link "$s" ~/.claude/skills/"$(basename "$s")"
done

link "$A/claude/statusline.sh"           ~/.claude/statusline.sh
link "$A/claude/hooks/speak-summary.py"  ~/.claude/hooks/speak-summary.py
link "$A/claude/output-styles"           ~/.claude/output-styles

if [[ -e ~/.claude/settings.json ]]; then
  echo "keep  ~/.claude/settings.json"
else
  cp "$A/claude/settings.json" ~/.claude/settings.json
  echo "copy  ~/.claude/settings.json"
fi
