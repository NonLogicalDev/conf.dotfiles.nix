{
  imports = [
    ../nl-scm-identity.nix
    ./jujutsu
    ./neovim
  ];

  programs.direnv = {
    enable = true;
    enableZshIntegration = true;
  };

  programs.mise = {
    enable = true;
    enableZshIntegration = true;
  };
}
