{ lib, ... }:

{
  imports = [
    ../pkgScmIdentity.nix
    ./atuin
    ./git
    ./shell
  ];

  config.programs.btop.enable = true;

  options.dotfiles.suites.environmentBase.shell.fzfTab.enableNativeModule = lib.mkOption {
    type = lib.types.bool;
    default = true;
    description = ''
      Whether fzf-tab may load its optional compiled Zsh module. Disable
      this for hosts whose system Zsh cannot load the Nix-built module.
    '';
  };
}
