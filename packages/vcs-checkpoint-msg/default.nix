{ pkgs, pname, ... }:

pkgs.writeShellApplication {
  name = pname;
  runtimeInputs = [ pkgs.coreutils ];
  text = builtins.readFile ./vcs-checkpoint-msg;

  meta = {
    description = "Print a checkpoint subject for any version control system";
    mainProgram = pname;
  };
}
