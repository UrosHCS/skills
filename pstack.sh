#!/usr/bin/env bash
# Switches between pstack (the t3-pstack plugin, none of this repo's skills)
# and this repo's skills (plugin disabled). Changes apply to new chats only.
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
plugin="t3-pstack@t3-pstack"
last="$here/.last-setup"

die() {
  echo "error: $*" >&2
  exit 1
}

usage() {
  echo "usage: pstack.sh on"
  echo "       pstack.sh off [<setup.sh arguments>]"
  echo "       pstack.sh status"
  echo
  echo "on:     delete this repo's skills and enable $plugin"
  echo "off:    disable $plugin and rerun setup.sh with the given arguments,"
  echo "        or with the ones it last ran with"
  echo "status: show which mode is active"
}

# Prints "enabled", "disabled" or "missing" for the user-scope install.
plugin_state() {
  claude plugin list --json |
    jq -r --arg id "$plugin" '
      [.[] | select(.id == $id and .scope == "user")] |
      if length == 0 then "missing"
      elif .[0].enabled then "enabled"
      else "disabled" end'
}

skill_count() {
  local n=0 dir
  for dir in "$HOME/.agents/skills"/*/; do
    [[ -f $dir/SKILL.md ]] && n=$((n + 1))
  done
  echo "$n"
}

case ${1:-} in
  on)
    [[ $# -eq 1 ]] || die "'on' takes no arguments"
    state=$(plugin_state)
    [[ $state != missing ]] ||
      die "$plugin is not installed; install it first (see README.md)"
    "$here/teardown.sh"
    if [[ $state == disabled ]]; then
      claude plugin enable "$plugin" --scope user
    fi
    echo "pstack is on. Start a new chat to use it."
    ;;
  off)
    shift
    if [[ $# -eq 0 ]]; then
      [[ -f $last ]] ||
        die "no saved setup arguments; run: pstack.sh off <folder>[,<folder>...]"
      args=()
      while IFS= read -r line; do args+=("$line"); done <"$last"
      set -- "${args[@]}"
    fi
    # setup.sh disables the plugin itself.
    "$here/setup.sh" "$@"
    echo "pstack is off. Start a new chat to use your skills."
    ;;
  status)
    echo "$plugin: $(plugin_state)"
    echo "skills in ~/.agents/skills: $(skill_count)"
    ;;
  -h | --help)
    usage
    ;;
  *)
    usage >&2
    exit 1
    ;;
esac
