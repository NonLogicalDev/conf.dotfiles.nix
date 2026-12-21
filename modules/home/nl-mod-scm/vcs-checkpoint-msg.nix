{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

{
  options.nl-mod-scm.vcs-checkpoint-msg.enable = lib.mkEnableOption "the vcs-checkpoint-msg command";

  config = lib.mkIf config.nl-mod-scm.vcs-checkpoint-msg.enable {
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.vcs-checkpoint-msg ];
  };
}
