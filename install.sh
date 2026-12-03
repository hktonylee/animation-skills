#!/usr/bin/env bash
# Registers the skills and runs the shared kit setup.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DEST="${CLAUDE_SKILLS_DIR:-$HOME/.claude/skills}"
PREFIX=/
if [ "${1:-}" = "--codex" ]; then
  DEST="${CODEX_SKILLS_DIR:-$ROOT/.agents/skills}"
  PREFIX='$'
  shift
fi
mkdir -p "$DEST"
for d in "$ROOT"/skills/*/; do
  name=$(basename "$d")
  target="${d%/}"
  link="$DEST/$name"
  if [ -L "$link" ] && [ "$(readlink "$link")" = "$target" ]; then
    continue
  fi
  if [ -e "$link" ] || [ -L "$link" ]; then
    echo "skip $name: $link already exists" >&2
    continue
  fi
  ln -s "$target" "$link"
  echo "linked $PREFIX$name"
done
bash "$ROOT/kit/setup.sh" "$@"
