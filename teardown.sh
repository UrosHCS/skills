#!/usr/bin/env bash
# Deletes every skill in ~/.agents/skills, which ~/.claude/skills points at.
set -euo pipefail
shopt -s nullglob

target="$HOME/.agents/skills"

# Only directories with a SKILL.md are skills; this leaves .system, .trash and
# synced, which the agents manage themselves.
count=0
for dir in "$target"/*/; do
  dir=${dir%/}
  [[ -f $dir/SKILL.md ]] || continue
  rm -rf "$dir"
  count=$((count + 1))
done

echo "Removed $count skills from $target"
