{ inputs, lib, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-mod-scm
    nl-cli-neovim
  ];

  nl-mod-scm.vcs-jujutsu.enable = lib.mkDefault true;
}
