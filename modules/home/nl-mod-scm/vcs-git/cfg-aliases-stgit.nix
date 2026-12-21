{ lib, pkgs }:

let
  inherit (import ./lib { inherit lib pkgs; }) gitAliasBashFile;
  stgAlias = command: gitAliasBashFile {
    file = ./lib/aliases/stg-aliases.sh;
    args = [ command ];
  };
in
{
  # StGit aliases are namespaced under Git's `stgit.alias` config. They are for
  # patch-stack workflows where a branch is treated as an editable queue rather
  # than a sequence of immutable commits.
  #
  # Refresh aliases are the core loop: update the current patch from the index
  # or working tree, optionally spilling unrelated edits back out.
  rf = stgAlias "refresh_patch";
  rfs = stgAlias "refresh_and_spill";
  spill = "stg refresh --spill";

  # Compact stack views and patch editing helpers. `lgs` shows applied patches
  # plus a short preview of unapplied patches so the queue shape is visible.
  l = stgAlias "show_short_series";
  s = stgAlias "show_patch";
  e = stgAlias "edit_patch";
  ed = stgAlias "edit_patch_diff";
  ls = stgAlias "list_patch_names";
  lg = stgAlias "show_series";
  lgf = stgAlias "show_series_with_descriptions";
  lga = stgAlias "show_all_patches";
  lgr = stgAlias "show_series_in_reverse";
  lgs = stgAlias "show_applied_and_upcoming_patches";

  patch = stgAlias "print_patch_template";

  # Checked refresh aliases stay inside StGit's namespace. Custom stg-utils
  # helpers are intentionally not exposed here until they are packaged.
  rc = "refresh --checked";
  rci = "refresh --checked --index";
  rcu = "refresh --checked --update";

  # Stack movement and bridge helpers. `replace` rebuilds the applied stack by
  # popping everything and pushing again; use it when queue order got stale.
  replace = stgAlias "rebuild_stack";
}
