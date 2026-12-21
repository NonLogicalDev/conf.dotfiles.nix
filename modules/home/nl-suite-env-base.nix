{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-cli-vcs-checkpoint-msg
    nl-cli-git-unmanaged
    nl-mod-shell
  ];

  programs.btop.enable = true;
}
