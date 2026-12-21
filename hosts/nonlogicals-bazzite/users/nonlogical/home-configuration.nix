{ inputs, pkgs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-suite-env-base
    nl-suite-env-dev
    nl-suite-env-extra
    ./home/vscodium.nix
    ./home/plasma.nix
    ./home/opencode.nix
    ./home/tmux.nix
  ];

  programs.home-manager.enable = true;

  home = {
    stateVersion = "25.05";
    username = "nonlogical";
    homeDirectory = "/home/nonlogical";
  };

  home.packages = [ pkgs.iosevka ];
  fonts.fontconfig.enable = true;

  # Bazzite owns the OS and native graphical applications. This profile is
  # standalone Home Manager on the existing Linux desktop.
  targets.genericLinux.enable = true;

  # Use the portable shell implementation with the host-provided Zsh SysExt.
  nl-suite-env-base.shell.fzfTab.enableNativeModule = false;

  nl-mod-scm.identity = {
    name = "NonLogical";
    email = "oleg@nonlogical.net";
    slug = "nonlogical";
  };
}
