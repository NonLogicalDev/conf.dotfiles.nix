#!/usr/bin/env bash

# Read revisions without taking a fresh working copy snapshot.
read_revision() {
  jj --ignore-working-copy "$@"
}

# Generate a short suffix for a temporary bookmark.
random_suffix() {
  (LC_ALL=C tr -dc 'a-z0-9' < /dev/urandom || true) | head -c 5
}

# Delete a local bookmark or forget a remote bookmark and its tracking ref.
cmd_remove_bookmark() (
  jj_ref="${1:-}"
  if [ -z "$jj_ref" ]; then
    echo >&2 "Error: must specify a reference as an argument"
    return 1
  fi

  jj_ref_local=$(echo "$jj_ref" | jq -Rr '(split("@")[0]) // ""')
  jj_ref_remote=$(echo "$jj_ref" | jq -Rr '(split("@")[1]) // ""')

  if [ -z "$jj_ref_remote" ]; then
    echo "Detected: local bookmark [$jj_ref]"
    (set -x;
      read_revision bookmark delete "$jj_ref_local"
    ) || true
  fi

  if [ -n "$jj_ref_remote" ]; then
    (set -x;
      read_revision bookmark untrack "$jj_ref"
      read_revision bookmark forget --include-remotes "$jj_ref_local"
      git update-ref -d "refs/heads/$jj_ref_remote/$jj_ref_local"
    ) || true
  fi
)

# Print the first bookmark on the nearest bookmarked ancestor.
cmd_show_nearest_bookmark() (
  jj --ignore-working-copy log \
    -n 1 -G \
    -r 'bookmarks() & ::@' \
    -T 'stringify(self.bookmarks().join("\n")).first_line() ++ "\n"'
)

# Print all bookmarks on the nearest bookmarked ancestor.
cmd_list_nearest_bookmarks() (
  jj --ignore-working-copy log \
    -n 1 -G \
    -r 'bookmarks() & ::@' \
    -T 'stringify(self.bookmarks().join("\n")) ++ "\n"'
)

# Compare the second revision with the fork point of the first and the working copy.
cmd_diff_between_bookmarks() (
  jj_bm_a="${1:-}" jj_bm_b="${2:-}"
  if [[ -z "$jj_bm_a" ]] || [[ -z "$jj_bm_b" ]]; then
    echo "Error: must specify a bookmark as an argument"
    return 1
  fi
  jj_change_id_a=$(read_revision log -n 1 -r "$jj_bm_a" -GT "self.change_id()")
  if [[ -z "$jj_change_id_a" ]]; then
    echo "Error: Could not find change_id for bookmark [$jj_bm_a] (bug)"
    return 1
  fi
  jj_change_id_b=$(read_revision log -n 1 -r "$jj_bm_b" -GT "self.change_id()")
  if [[ -z "$jj_change_id_b" ]]; then
    echo "Error: Could not find change_id for bookmark [$jj_bm_b] (bug)"
    return 1
  fi
  read_revision diff -f "fork_point(@|$jj_change_id_a)" -t "$jj_change_id_b"
)

# Compare the working copy with its fork point from the selected revision.
cmd_diff_from_bookmark() (
  jj_bm="${1:-}"
  if [[ -z "$jj_bm" ]]; then
    echo "Error: must specify a bookmark as an argument"
    return 1
  fi
  jj --ignore-working-copy diff -f "fork_point(@|$jj_bm)" -t "@"
)

# Compare divergent commits and suggest a repair when their trees match.
cmd_inspect_divergent_change() (
  jj_ref="${1:-@}"

  jj_commit_ids=$(jj --ignore-working-copy log -r "change_id($(cmd_show_change_id "$jj_ref"))" -GT 'separate("\t", self.change_id(), commit_timestamp(self), self.commit_id()) ++ "\n"' | sort -n)
  echo "$jj_commit_ids"

  if [ "$(echo "$jj_commit_ids" | wc -l)" -lt 2 ]; then
    echo >&2 "OK: less than 2 commits found for reference [$jj_ref], reference is not divergent"
    return 0
  fi

  local -a jj_git_shas_array=()
  while IFS=$'\t' read -r jj_commit_id jj_timestamp jj_git_sha; do
    jj_git_shas_array+=( "$jj_git_sha" )
  done <<< "$jj_commit_ids"

  echo "Diverging commit id options:"
  echo "  ${jj_git_shas_array[@]}"

  if [ "$(echo "$jj_commit_ids" | wc -l)" -gt 2 ]; then
    echo >&2 "Error: more than 2 commits found for reference [$jj_ref], reference is super divergent"
    return 1
  fi

  summary_output=$(git diff-tree --no-commit-id --name-status -r "${jj_git_shas_array[0]}" "${jj_git_shas_array[1]}")
  echo "Checking for differences between the commits..."
  if [ -n "$summary_output" ]; then
    echo "Showing full diff..."
    echo "================================================"
    echo "$summary_output"
    echo "================================================"
    if gum confirm "Show full diff?"; then
      echo "Showing full diff..."
      echo "================================================"
      git diff "${jj_git_shas_array[0]}:" "${jj_git_shas_array[1]}:" | cat
      echo "================================================"
    fi
  else
    echo "  No differences found."
    echo "Undiverge the change by running:"
    echo "  jj new ${jj_git_shas_array[1]} && jj abandon ${jj_git_shas_array[0]}"
  fi
)

# Print the change ID for a revision or the working copy.
cmd_show_change_id() {
  jj --ignore-working-copy log -n 1 -GT 'self.change_id()' -r "${1:-@}"
}

# Create a bookmark with a random suffix on the chosen change.
cmd_create_random_bookmark() (
  prefix="${1:-}"
  target="${2:-}"

  if [[ -z "$target" ]]; then
    target=$(
      read_revision log -r 'trunk()..@ & mine()' -GT \
        'separate(" ", self.change_id(), self.author().email().local(), "--", self.bookmarks().join(", "), "--", self.description().first_line()) ++ "\n"' \
      | gum choose --header "Select a target change-id" --limit 1 \
      | cut -d' ' -f1
    )
    if [[ -z "$target" ]]; then
      echo >&2 "Error: Must provide a target change-id as an argument"
      return 1
    fi
  fi
  if [[ -z "$prefix" ]]; then
    prefix=$(gum input --placeholder "Bookmark prefix" --value "${JJ_BOOKMARK_PREFIX:-work}")
  fi

  jj_json=$(read_revision log -n 1 -r "$target" -GT 'json(self)')
  if [[ -z "$jj_json" ]]; then
    echo >&2 "Error: Could not find change_id for target [$target]"
    return 1
  fi

  jj_change_id=$(echo "$jj_json" | jq -r '.change_id // ""')
  if [[ -z "$jj_change_id" ]]; then
    echo >&2 "Error: Could not find change_id for target [$target] (bug)"
    return 1
  fi

  jj_bookmark_name="$prefix-$(random_suffix)"
  ( set -x; jj bookmark create "$jj_bookmark_name" -r "$jj_change_id" )
)

# Force-push one change to its author’s change or bookmark reference.
cmd_push_change() (
  jj_ref="${1:-@}"
  jj_remote="${2:-origin}"

  if [ -z "$jj_ref" ]; then
    echo >&2 "Error: must specify a reference as an argument"
    return 1
  fi
  if [ -z "$jj_remote" ]; then
    echo >&2 "Error: must specify a remote as an argument (default: origin)"
    return 1
  fi

  commit_json=$(read_revision log -n 1 -r "$jj_ref" -GT 'json(self)')
  if [ -z "$commit_json" ]; then
    echo >&2 "Error: Could not find commit for reference [$jj_ref]"
    return 1
  fi

  jj_change_id=$(echo "$commit_json" | jq -r '.change_id // ""')
  if [ -z "$jj_change_id" ]; then
    echo >&2 "Error: Could not find change_id for bookmark [$jj_ref] (bug)"
    return 1
  fi

  jj_change_id_short="${jj_change_id:0:8}"
  bookmarks_json=$(read_revision log -n 1 -r "$jj_change_id" -GT 'json(self.bookmarks())')
  bookmarks_found=$(echo "$bookmarks_json" | jq -r --arg ref "$jj_ref" '.[]? | select(.name == $ref) | .name')

  bookmark_selected=""
  bookmark_empty="(change-id: $jj_change_id_short)"

  if [ -z "$bookmark_selected" ] && [ "$(printf "%s" "$bookmarks_found" | wc -l)" -ge 0 ]; then
    bookmark_selected=$({ echo "$bookmark_empty"; echo "$bookmarks_found"; } | gum choose --header "Select a bookmark to push as" --limit 1)
    if [ -z "$bookmark_selected" ]; then
      echo >&2 "Aborting: No bookmark option selected, assuming Ctrl-C was pressed"
      return 1
    fi
  fi
  if [ "$bookmark_selected" = "$bookmark_empty" ]; then
    bookmark_selected=""
  fi

  jj_author=$(echo "$commit_json" | jq -r '.author.email // ""' | cut -d@ -f1)
  if [ -z "$jj_author" ]; then
    echo >&2 "Error: Could not find author for bookmark [$jj_ref] (bug)"
    return 1
  fi

  git_commit_id=$(echo "$commit_json" | jq -r '.commit_id // ""')
  if [ -z "$git_commit_id" ]; then
    echo >&2 "Error: Could not find commit_id for bookmark [$jj_ref] (bug)"
    return 1
  fi

  if [ -z "$bookmark_selected" ]; then
    ( set -x;
      git push "$jj_remote" -f "$git_commit_id:refs/heads/$jj_author/jj-change-id/$jj_change_id_short"
    )
  fi
  if [ -n "$bookmark_selected" ]; then
    ( set -x;
      git push "$jj_remote" -f "$git_commit_id:refs/heads/$jj_author/jj-bookmark/$bookmark_selected"
    )
  fi
)

# Choose a local bookmark interactively and push its change.
cmd_push_bookmark_interactively() (
  jj_local_bookmarks=$(read_revision log -GT 'json(self.bookmarks())' -r 'bookmarks() & mine()' | jq -r '.[]|.name')
  if [[ -n "${JJ_BOOKMARK_EXCLUDE_PATTERN:-}" ]]; then
    jj_local_bookmarks=$(printf '%s\n' "$jj_local_bookmarks" | grep -v -- "$JJ_BOOKMARK_EXCLUDE_PATTERN" || true)
  fi

  bookmark_empty="---"
  bookmark_selected=$({ echo "$bookmark_empty"; echo "$jj_local_bookmarks"; } | gum choose --header "Select a bookmark to push" --limit 1)
  if [ "$bookmark_selected" = "$bookmark_empty" ]; then
    echo >&2 "Aborting: no bookmarks selected"
    return 1
  fi

  cmd_push_change "$bookmark_selected"
)

# Print the backing Git commit ID for a Jujutsu revision.
cmd_show_commit_id() {
  jj --ignore-working-copy log -n 1 -GT 'self.commit_id()' -r "${1:-@}"
}

# Fold the stack into the nearest bookmark and keep its description.
cmd_squash_into_bookmark() {
  jj squash --use-destination-message --from "closest_bookmark(@)..@" --to "closest_bookmark(@)"
}

# Fold the current change into its parent and keep the parent’s description.
cmd_squash_into_parent() {
  jj squash --use-destination-message --from "@" --to "@-"
}

# Invoke only commands defined by this library.
main() {
  local command="cmd_${1:-}"
  if [[ ! $command =~ ^cmd_[a-z_]+$ ]] || ! declare -F "$command" >/dev/null; then
    printf 'Unknown jj command: %s\n' "${1:-}" >&2
    return 2
  fi
  shift
  "$command" "$@"
}

if [[ ${BASH_SOURCE[0]} == "$0" ]]; then
  set -euo pipefail
  main "$@"
fi
