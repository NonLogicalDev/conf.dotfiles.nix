{ inputs, pkgs, ... }:

{
  imports = [
    inputs.self.homeModules.nl-core
    inputs.self.homeModules.nl-suite-env-base
    inputs.self.homeModules.nl-suite-env-dev
    inputs.self.homeModules.nl-suite-env-extra
    ./home/vscodium.nix
    ./home/plasma.nix
    ./home/opencode.nix
    ./home/tmux.nix
  ];

  home = {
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

  nl-scm-identity = {
    name = "NonLogical";
    email = "oleg@nonlogical.net";
    slug = "nonlogical";
  };
}
