{ lib, pkgs }:

let
  # Mercurial expands "$@" before launching the shell. Pass the script as a
  # file so only the user's arguments are expanded.
  bash = lib.getExe pkgs.bash;
  alias = file: "!${lib.escapeShellArgs [ bash file ]} \"$@\"";
in
{
  hgAliasBashFile =
    { file }:
    alias (pkgs.writeText (baseNameOf file) (builtins.readFile file));

  hgAliasBash =
    { script }:
    alias (pkgs.writeText "hg-alias.bash" script);
}
