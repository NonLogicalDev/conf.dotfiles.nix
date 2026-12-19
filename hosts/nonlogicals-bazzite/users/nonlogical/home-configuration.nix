{ inputs, pkgs, ... }:

{
  imports = [
    inputs.self.homeModules.core
    inputs.self.homeModules.suiteEnvironmentBase
    inputs.self.homeModules.suiteEnvironmentDev
    inputs.self.homeModules.suiteEnvironmentExtra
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
  dotfiles.suites.environmentBase.shell.fzfTab.enableNativeModule = false;

  dotfiles.scmIdentity = {
    name = "NonLogical";
    email = "oleg@nonlogical.net";
    slug = "nonlogical";
  };
}
