{ lib, pkgs }:

let
  bash = lib.getExe pkgs.bash;
  # Git and StGit append the user's arguments to shell aliases.
  alias = args: "!${lib.escapeShellArgs args}";
in
{
  gitAliasBash =
    { script, shellArg0 ? "" }:
    alias [ bash "-c" script shellArg0 ];

  gitAliasBashFile =
    { file, args ? [ ] }:
    let
      script = pkgs.writeText (baseNameOf file) (builtins.readFile file);
    in
    alias (builtins.concatLists [ [ bash script ] args ]);
}
