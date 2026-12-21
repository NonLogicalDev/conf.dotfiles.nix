#!/usr/bin/env bash

# Edit the current patch.
cmd_edit_patch() {
  stg edit "$@"
}

# Open the patch editor with the diff included.
cmd_edit_patch_diff() {
  stg edit --diff "$@"
}

# Show five nearby patches and their descriptions.
cmd_show_short_series() {
  stg series -d --short=5 "$@"
}

# Show the patch series with descriptions.
cmd_show_series() {
  stg series -d "$@"
}

# Include patches from the full series.
cmd_show_all_patches() {
  stg series -d -A "$@"
}

# List patch names alongside their descriptions.
cmd_show_series_with_descriptions() {
  stg series -d "$@"
}

# Reverse the colored patch listing.
cmd_show_series_in_reverse() {
  stg series -d --color=always "$@" | awk '{ line[NR]=$0 } END { for (i=NR; i>0; --i) print line[i] }'
}

# Show applied patches and the next four pending patches.
cmd_show_applied_and_upcoming_patches() {
  (stg series -AP && stg series -UP | sed -n '1,4p') | xargs stg series -d "$@"
}

# List patch names without status prefixes.
cmd_list_patch_names() {
  stg series --noprefix "$@"
}

# Print the patch editing template with its diff.
cmd_print_patch_template() {
  stg edit --diff --save-template - "$@"
}

# Pop the stack and push the requested patches again.
cmd_rebuild_stack() {
  stg pop -a && stg push "$@"
}

# Fold working tree changes into the current patch.
cmd_refresh_patch() {
  stg refresh "$@"
}

# Refresh the patch and spill its changes into the worktree.
cmd_refresh_and_spill() {
  stg refresh --spill "$@"
}

# Display a patch without a pager.
cmd_show_patch() {
  env GIT_PAGER=cat stg show "$@"
}

# Invoke only commands defined by this library.
main() {
  local command="cmd_${1:-}"
  if [[ ! $command =~ ^cmd_[a-z_]+$ ]] || ! declare -F "$command" >/dev/null; then
    printf 'Unknown stg command: %s\n' "${1:-}" >&2
    return 2
  fi
  shift
  "$command" "$@"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  set -euo pipefail
  main "$@"
fi
