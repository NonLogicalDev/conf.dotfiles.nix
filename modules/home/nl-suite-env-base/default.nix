{ inputs, lib, pkgs, ... }:

{
  imports = [
    ../nl-scm-identity.nix
    ../nl-unmanaged
    ./atuin
    ./git
    ./shell
  ];

  config = {
    programs.btop.enable = true;
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.vcs-checkpoint-msg ];
  };

  options.nl-suite-env-base.shell.fzfTab.enableNativeModule = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Whether fzf-tab may load its optional compiled Zsh module. Disable
      this for hosts whose system Zsh cannot load the Nix-built module.
    '';
  };
}
