{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-cli-vcs-checkpoint-msg
    nl-cli-btop
    nl-cli-git-unmanaged
    nl-mod-shell
  ];
}
