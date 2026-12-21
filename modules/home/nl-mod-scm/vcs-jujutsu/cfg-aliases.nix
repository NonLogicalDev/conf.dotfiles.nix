{ lib, pkgs, checkpoint, ... }:

let
  inherit (import ./lib { inherit lib pkgs; }) jjAliasBashFile jjAlias;
in

{
  # These aliases are user workflow, not reusable command packages. Keeping them
  # in jujutsu config preserves `jj <alias>` muscle memory while Home Manager
  # still owns the rendered TOML.
  programs.jujutsu.settings.aliases = {
    checkpoint = lib.mkIf checkpoint (jjAliasBashFile { file = ./lib/aliases/checkpoint.bash; });

    # Tiny namespace shorthands for commands that are frequent but verbose.
    wt = [ "workspace" ];
    ws = [ "workspace" ];
    f = [ "file" ];

    # Print the JJ change id for a rev. This is the stable review/discussion
    # handle in JJ, distinct from the Git commit sha.
    id = jjAlias "show_change_id";

    # Print the backing Git commit id for a rev. Useful when crossing the JJ/Git
    # boundary for pushes, GitHub links, or external tooling.
    sha = jjAlias "show_commit_id";

    # Move the nearest bookmark forward to the closest non-empty pushable change.
    # This is the common "advance my branch pointer after editing a stack" move.
    tug = [
      "bookmark"
      "move"
      "--from"
      "closest_bookmark(@)"
      "--to"
      "closest_pushable(@)"
    ];

    # Diff formatter toggles. The default profile uses Git-style diffs; these
    # aliases make it cheap to switch between Git compatibility and JJ words.
    diff-git = [
      "diff"
      "--config"
      "ui.diff-formatter=:git"
    ];
    diff-jj = [
      "diff"
      "--config"
      "ui.diff-formatter=:color-words"
    ];

    # Compare the current change to the fork point with a named bookmark. This
    # answers "what is my branch doing relative to that bookmark?"
    diff-to = jjAlias "diff_from_bookmark";

    # Compare the fork-point-to-bookmark range between two bookmarks. This is
    # for branch/review archaeology when two named stacks diverged.
    diff-bw = jjAlias "diff_between_bookmarks";

    # Push a JJ change to Git using either an existing bookmark or a generated
    # change-id branch. This keeps review publishing explicit and avoids
    # accidentally pushing every local bookmark.
    send = jjAlias "push_change";

    # Interactive wrapper around `send` for the common case where the target
    # bookmark should be selected from current local bookmarks.
    sendi = jjAlias "push_bookmark_interactively";

    # Divergent-change triage helper. JJ can have multiple commits for one
    # change id; this checks whether the divergent commits actually differ and
    # prints the repair command when they do not.
    "fix-div" = jjAlias "inspect_divergent_change";

    # Delete or forget a local/remote bookmark. The name is intentionally loud
    # because it removes references, not changes.
    begone = jjAlias "remove_bookmark";

    # Squash the current branch stack back into the nearest bookmark while
    # preserving the destination message. Useful after a series of small fixups.
    sqb = jjAlias "squash_into_bookmark";

    # Squash the current change into its parent. This is the one-change version
    # of `sqb` for immediate local cleanup.
    sqp = jjAlias "squash_into_parent";

    # Create a short random bookmark on a chosen change. This is a lightweight
    # way to mark a useful point in a stack without inventing a polished branch
    # name before the work deserves one.
    mark = jjAlias "create_random_bookmark";
  };
}
