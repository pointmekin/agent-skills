#!/usr/bin/env bash
# Symlink every skill in ./skills into each agent's user-level skills folder.
# ~/.agents/skills: Codex and most other agents. ~/.claude/skills: Claude Code.
set -euo pipefail

repo="$(cd "$(dirname "$0")" && pwd)"
targets=("$HOME/.agents/skills" "$HOME/.claude/skills")

for target in "${targets[@]}"; do
  mkdir -p "$target"
  for skill in "$repo"/skills/*/; do
    name="$(basename "$skill")"
    dest="$target/$name"
    # A real folder belongs to another installer (npx skills, ECC). Leave it.
    if [[ -e "$dest" && ! -L "$dest" ]]; then
      echo "skip  $dest (not a symlink)"
      continue
    fi
    ln -sfn "${skill%/}" "$dest"
    echo "link  $dest"
  done
done
