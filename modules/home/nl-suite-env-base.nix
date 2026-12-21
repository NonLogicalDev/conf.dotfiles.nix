{ inputs, lib, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-mod-scm
    nl-mod-shell
  ];

  nl-mod-scm.vcs-git.enable = lib.mkDefault true;
  nl-mod-scm.vcs-checkpoint-msg.enable = lib.mkDefault true;
  programs.btop.enable = true;
}
