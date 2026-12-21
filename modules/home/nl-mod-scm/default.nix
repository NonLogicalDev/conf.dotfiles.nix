{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

{
  imports = [
    ./vcs-git
    ./vcs-jujutsu
    ./vcs-mercurial
    ./vcs-sapling
  ];

  options.nl-mod-scm.identity = {
    name = lib.mkOption {
      type = lib.types.str;
      description = "Author name for source control.";
    };

    email = lib.mkOption {
      type = lib.types.str;
      description = "Author email for source control.";
    };

    slug = lib.mkOption {
      type = lib.types.strMatching "[A-Za-z0-9._-]+";
      description = "Short identifier for personal namespaces such as Jujutsu bookmarks.";
    };
  };

  options.nl-mod-scm.vcs-checkpoint-msg.enable = lib.mkEnableOption "the vcs-checkpoint-msg command";

  config = lib.mkIf config.nl-mod-scm.vcs-checkpoint-msg.enable {
    home.packages = [ inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.vcs-checkpoint-msg ];
  };
}
