{ lib, ... }:

{
  imports = [
    ./vcs-checkpoint-msg.nix
    ./vcs-git
    ./vcs-jujutsu
    ./vcs-mercurial.nix
    ./vcs-sapling.nix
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
}
