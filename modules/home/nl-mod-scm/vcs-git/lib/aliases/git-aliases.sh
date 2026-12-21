#!/usr/bin/env bash

# Pick paths with fzf and stage their changes.
cmd_add_interactively() {
  git status -u --porcelain | fzf -m | cut -c 3- | xargs git add "$@"
}

# Show the status of paths with unresolved conflicts.
cmd_show_conflicts() {
  git --no-pager diff --name-status --diff-filter=U "$@"
}

# Print only the paths with unresolved conflicts.
cmd_list_conflicted_files() {
  git --no-pager diff --name-only --diff-filter=U "$@"
}

# Show file status for the selected commit.
cmd_show_changed_files() {
  git --no-pager show --format="" --name-status "$@"
}

# List file names touched by the selected commit.
cmd_list_changed_files() {
  git --no-pager show --format="" --name-only "$@"
}

# Show first-parent commits since the upstream branch.
cmd_show_local_commits() {
  git log -n 10 --first-parent --pretty=nice-cons "$(cmd_show_upstream)..HEAD" "$@"
}

# Align the recent log in columns.
cmd_show_commit_table() {
  git log -n 10 --first-parent --pretty=nice-cols --color "$@" | column -t -s "::"
}

# Show recent commits that are ahead of upstream.
cmd_show_commits_ahead() {
  git log -n 100 --first-parent --pretty=nice "$(cmd_show_upstream)..HEAD" "$@"
}

# Show recent upstream commits missing locally.
cmd_show_commits_behind() {
  git log -n 100 --first-parent --pretty=nice "HEAD..$(cmd_show_upstream)" "$@"
}

# List paths marked as assumed unchanged.
cmd_list_assumed_unchanged_files() {
  git ls-files -v "$@" | sed -n 's/^[a-z] //p'
}

# Pass arguments directly to StGit.
cmd_run_stgit() {
  stg "$@"
}

# List applied patches in the current stack.
cmd_list_applied_patches() {
  stg series -A "$@"
}

# Edit the current patch with StGit.
cmd_edit_stack_patch() {
  stg edit "$@"
}

# Move the stack to a selected patch.
cmd_go_to_patch() {
  stg goto "$@"
}

# Initialize an StGit stack on this branch.
cmd_initialize_stack() {
  stg init "$@"
}

# List the patches in the stack.
cmd_list_stack_patches() {
  stg series "$@"
}

# Create an StGit patch.
cmd_create_patch() {
  stg new "$@"
}

# Pop patches from the stack.
cmd_pop_patch() {
  stg pop "$@"
}

# Push patches onto the stack.
cmd_push_patch() {
  stg push "$@"
}

# Refresh the current StGit patch.
cmd_refresh_stack_patch() {
  stg refresh "$@"
}

# Rename an StGit patch.
cmd_rename_patch() {
  stg rename "$@"
}

# Run the StGit stack diff command.
cmd_show_stack_diff() {
  stg sd "$@"
}

# Display the current patch series.
cmd_show_patch_series() {
  stg series "$@"
}

# Rebase the current branch onto its upstream.
cmd_rebase_onto_upstream() {
  git rebase "$(cmd_show_upstream)" "$@"
}

# Pick paths with fzf and unstage their changes.
cmd_reset_interactively() {
  git status -u --porcelain | fzf -m | cut -c 3- | xargs git reset -- "$@"
}

# Pick paths with fzf and discard their unstaged changes.
cmd_restore_interactively() {
  git status -u --porcelain | fzf -m | cut -c 3- | xargs git restore -- "$@"
}

# Run a command from the repository root.
cmd_run_from_repository_root() {
  (cd "$(git rev-parse --show-toplevel)" && "$@")
}

# Show per-file line counts followed by a summary.
cmd_show_change_statistics() {
  git --no-pager show --numstat --shortstat --format= "$@"
}

# Resolve the upstream of the given branch or HEAD.
cmd_show_upstream() {
  git rev-parse --abbrev-ref "${1:-HEAD}@{upstream}"
}

# Invoke only commands defined by this library.
main() {
  local command="cmd_${1:-}"
  if [[ ! $command =~ ^cmd_[a-z_]+$ ]] || ! declare -F "$command" >/dev/null; then
    printf 'Unknown git command: %s\n' "${1:-}" >&2
    return 2
  fi
  shift
  "$command" "$@"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  set -euo pipefail
  main "$@"
fi
