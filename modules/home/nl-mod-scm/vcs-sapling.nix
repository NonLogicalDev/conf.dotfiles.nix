{ config, lib, ... }:

let
  cfg = config.nl-mod-scm;
in
{
  options.nl-mod-scm.vcs-sapling.enable = lib.mkEnableOption "Sapling";

  config.programs.sapling = lib.mkIf cfg.vcs-sapling.enable {
    enable = true;
    userName = cfg.identity.name;
    userEmail = cfg.identity.email;
  };
}
