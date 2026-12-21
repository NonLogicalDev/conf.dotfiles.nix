{ config, lib, pkgs, ... }:

let
  cfg = config.nl-mod-scm;
in
{
  options.nl-mod-scm.vcs-mercurial.enable = lib.mkEnableOption "Mercurial";

  config.programs.mercurial = lib.mkIf cfg.vcs-mercurial.enable {
    enable = true;
    aliases = import ./cfg-aliases.nix {
      inherit lib pkgs;
      checkpoint = cfg.vcs-checkpoint-msg.enable;
    };
    userName = cfg.identity.name;
    userEmail = cfg.identity.email;
  };
}
