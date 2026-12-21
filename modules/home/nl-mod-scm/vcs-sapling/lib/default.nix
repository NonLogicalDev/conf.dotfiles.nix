{ lib, pkgs }:

let
  # Sapling expands "$@" before launching the shell. Pass the script as a
  # file so only the user's arguments are expanded.
  bash = lib.getExe pkgs.bash;
  alias = file: "!${lib.escapeShellArgs [ bash file ]} \"$@\"";
in
{
  slAliasBashFile =
    { file }:
    alias (pkgs.writeText (baseNameOf file) (builtins.readFile file));

  slAliasBash =
    { script }:
    alias (pkgs.writeText "sl-alias.bash" script);
}
