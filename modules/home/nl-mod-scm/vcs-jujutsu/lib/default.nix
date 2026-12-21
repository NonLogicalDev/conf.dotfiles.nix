{ lib, pkgs }:

let
  bashExe = lib.getExe pkgs.bash;
in
rec {
  # Jujutsu passes alias arguments as an argv array to the selected shell.
  jjAliasBash =
    {
      script,
      shellArg0 ? "",
    }:
    [
      "util"
      "exec"
      "--"
      bashExe
      "-c"
      script
      shellArg0
    ];

  jjAlias = command: jjAliasBashFile {
    file = ./aliases/jj-aliases.sh;
    args = [ command ];
  };

  jjAliasBashFile =
    { file, args ? [ ] }:
    builtins.concatLists [
      [ "util" "exec" "--" bashExe file ]
      args
    ];
}
