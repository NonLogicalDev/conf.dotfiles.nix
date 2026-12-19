{ lib, ... }:

{
  # Git and Jujutsu share the host's author identity even when enabled separately.
  options.dotfiles.scmIdentity = {
    name = lib.mkOption {
      type = lib.types.str;
      description = ''
        Human name written to source-control tools such as Git and Jujutsu.
      '';
    };

    email = lib.mkOption {
      type = lib.types.str;
      description = ''
        Email address written to source-control tools such as Git and Jujutsu.
      '';
    };

    slug = lib.mkOption {
      type = lib.types.strMatching "[A-Za-z0-9._-]+";
      description = ''
        Short source-control identity slug used for personal namespaces, such
        as Jujutsu bookmark globs derived as `<slug>/*`. This must be one
        namespace segment: no slashes, quotes, glob characters, or whitespace.
      '';
    };
  };
}
