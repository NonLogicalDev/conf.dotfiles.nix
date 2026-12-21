#!/usr/bin/env bash

# Save the working tree with the requested role and note.
cmd_checkpoint() {
  local message
  message=$(vcs-checkpoint-msg "$@") || return
  git reset --quiet || return
  git add -A || return
  git commit -m "$message"
}

# Forward the command arguments to the standalone checkpoint.
main() {
  cmd_checkpoint "$@"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  set -euo pipefail
  main "$@"
fi
