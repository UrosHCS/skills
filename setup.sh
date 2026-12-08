#!/usr/bin/env bash
# Replaces the skills in ~/.agents/skills with the ones from the given folders.
set -euo pipefail
shopt -s nullglob

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
source_root="$here/skills"
target="$HOME/.agents/skills"
claude_link="$HOME/.claude/skills"
pstack_plugin="t3-pstack@t3-pstack"

die() {
  echo "error: $*" >&2
  exit 1
}

usage() {
  echo "usage: setup.sh <folder>[,<folder>...] [--skip=<skill>[,<skill>...]]"
  echo "folders: $(cd "$source_root" && echo *)"
}

folders=""
skip=""
for arg in "$@"; do
  case $arg in
    -h | --help) usage; exit 0 ;;
    --skip=*) skip="$skip,${arg#--skip=}" ;;
    -*) die "unknown option: $arg" ;;
    *)
      [[ -z $folders ]] || die "folders must be one comma-separated argument"
      folders=$arg
      ;;
  esac
done
[[ -n $folders ]] || { usage >&2; exit 1; }

# Everything is validated before anything is deleted.
skip_names=" $(echo "$skip" | tr ',' ' ') "
selected=()
names=" "
found=" "
for folder in $(echo "$folders" | tr ',' ' '); do
  [[ $folder != */* && $folder != .* && -d $source_root/$folder ]] ||
    die "unknown folder: $folder"
  for dir in "$source_root/$folder"/*/; do
    dir=${dir%/}
    name=${dir##*/}
    [[ -f $dir/SKILL.md ]] || continue
    if [[ $skip_names == *" $name "* ]]; then
      found="$found$name "
      continue
    fi
    [[ $names != *" $name "* ]] || die "skill selected twice: $name"
    names="$names$name "
    selected+=("$dir")
  done
done

for name in $skip_names; do
  [[ $found == *" $name "* ]] || die "cannot skip '$name': not in $folders"
done
[[ ${#selected[@]} -gt 0 ]] || die "no skills to copy"

if [[ -d $claude_link && ! -L $claude_link && ! $claude_link -ef $target ]]; then
  [[ -z $(ls -A "$claude_link") ]] ||
    die "$claude_link is a non-empty directory; move it away and rerun"
fi

mkdir -p "$target" "$HOME/.claude"

"$here/teardown.sh" >/dev/null

for dir in "${selected[@]}"; do
  rm -rf "$target/${dir##*/}"
  cp -R "$dir" "$target/"
done

if [[ -L $claude_link ]]; then
  rm "$claude_link"
elif [[ -d $claude_link && ! $claude_link -ef $target ]]; then
  rmdir "$claude_link"
fi
[[ -e $claude_link ]] || ln -s "$target" "$claude_link"

# Your skills and pstack are never on together; pstack.sh switches between them.
pstack_enabled=$(claude plugin list --json |
  jq -r --arg id "$pstack_plugin" \
    'any(.[]; .id == $id and .scope == "user" and .enabled)')
if [[ $pstack_enabled == true ]]; then
  claude plugin disable "$pstack_plugin" --scope user
fi

# pstack.sh off reruns setup with these.
printf '%s\n' "$@" >"$here/.last-setup"

echo "Installed ${#selected[@]} skills into $target"
