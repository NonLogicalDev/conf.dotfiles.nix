#!/usr/bin/env bash

# Save the working tree with the requested role and note.
cmd_checkpoint() {
  local message change
  message=$(vcs-checkpoint-msg "$@") || return
  change=$(jj log --no-graph -r '@ & ~empty()' -T 'change_id') || return
  if [[ -z "$change" ]]; then
    echo "Nothing to checkpoint."
    return 0
  fi
  jj commit -m "$message"
}

# Forward the command arguments to the standalone checkpoint.
main() {
  cmd_checkpoint "$@"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  set -euo pipefail
  main "$@"
fi
