{ lib, pkgs, checkpoint }:

let
  inherit (import ./lib { inherit lib pkgs; }) gitAliasBashFile;
  gitAlias = command: gitAliasBashFile {
    file = ./lib/aliases/git-aliases.sh;
    args = [ command ];
  };
in
{
  # Tiny muscle-memory shorthands. These are intentionally boring and mirror
  # common Git subcommands rather than inventing new behavior.
  s = "show";
  b = "branch";
  co = "checkout";
  sw = "switch";

  # Local-stack log views. Most of these focus on first-parent history because
  # the daily review habit is "what changed on my branch since upstream?"
  l = gitAlias "show_local_commits";
  lg = "log -n 10 --first-parent --pretty=nice";
  lgr = "lg --reverse";
  lgf = "log -n 10 --first-parent --pretty=nice-sep --name-status";
  lgg = "log -n 10 --graph --pretty=nice-cons";
  lgt = gitAlias "show_commit_table";
  lgu = gitAlias "show_commits_ahead";
  lguu = gitAlias "show_commits_behind";

  # Pull/merge aliases encode the preferred safe defaults: rebase local work or
  # fast-forward only; do not accidentally create merge commits while syncing.
  pullr = "pull --rebase";
  pullff = "pull --ff-only";
  mergeff = "merge --ff-only";

  # Status and file-listing shortcuts are optimized for scripts and compact
  # terminal prompts, not for porcelain explanations.
  st = "status -s";
  stu = "status -su";
  ls = "ls-files --exclude-standard";
  stat = gitAlias "show_change_statistics";

  # Diff aliases keep cached/staged diff muscle memory available under several
  # names accumulated over time.
  d = "diff";
  dc = "diff --cached";
  diffc = "diff --cached";
  cdiff = "diff --cached";

  # Commit and rebase shorthands. `ca` is intentionally no-edit because the
  # common use is "fold this small fix into the current commit".
  checkpoint = lib.mkIf checkpoint (gitAliasBashFile { file = ./lib/aliases/checkpoint.bash; });
  c = "commit";
  cm = "commit -m";
  ca = "commit --amend --no-edit";
  cae = "commit --amend";

  rb = "rebase";
  rbe = "rebase --edit";
  rbc = "rebase --continue";
  rbi = "rebase -i";
  rbu = gitAlias "rebase_onto_upstream";

  cp = "cherry-pick";

  # Submodule aliases are only update helpers; clone/init policy should stay in
  # project-specific docs, not global Git config.
  su = "submodule update";
  suc = "submodule update --checkout";

  # Assume-unchanged helpers are for noisy local files that should not appear
  # in every status. `ls-untracked` lists files currently hidden this way.
  ls-untracked = gitAlias "list_assumed_unchanged_files";
  untrack = "update-index --assume-unchanged";
  track = "update-index --no-assume-unchanged";

  # Directory helpers make shell aliases/scripts independent of the current
  # subdirectory inside a repository.
  sum = "show --format=medium --stat";
  dir-root = "rev-parse --path-format=absolute --show-toplevel";
  root = "dir-root";
  dir-git = "rev-parse --path-format=absolute --git-dir";
  dir-db = "rev-parse --path-format=absolute --git-common-dir";

  # `upstream` is used by the log and rebase aliases above. It defaults to HEAD
  # but accepts another ref when a script needs to query a different branch.
  upstream = gitAlias "show_upstream";

  # Run commands from the repository root. This keeps fzf-selected paths and
  # helper scripts stable when invoked from nested directories.
  run = gitAlias "run_from_repository_root";

  # Interactive staging/reset/restore. These deliberately use porcelain output
  # plus fzf instead of a larger TUI so they remain small and scriptable.
  addi = gitAlias "add_interactively";
  reseti = gitAlias "reset_interactively";
  restorei = gitAlias "restore_interactively";

  # Commit/file inspection helpers for review and conflict triage.
  files = gitAlias "show_changed_files";
  files-ls = gitAlias "list_changed_files";
  conflicts = gitAlias "show_conflicts";
  conflicts-ls = gitAlias "list_conflicted_files";

  # `q*` aliases are a personal compatibility layer over StGit. The Git module
  # installs `stgit` so these aliases work on a clean profile.
  q = gitAlias "run_stgit";
  qinit = gitAlias "initialize_stack";
  qsd = gitAlias "show_stack_diff";
  qls = gitAlias "list_stack_patches";
  qseries = gitAlias "show_patch_series";
  qapplied = gitAlias "list_applied_patches";
  qnew = gitAlias "create_patch";
  qrefresh = gitAlias "refresh_stack_patch";
  qedit = gitAlias "edit_stack_patch";
  qrename = gitAlias "rename_patch";
  qpush = gitAlias "push_patch";
  qpop = gitAlias "pop_patch";
  qgoto = gitAlias "go_to_patch";
}
