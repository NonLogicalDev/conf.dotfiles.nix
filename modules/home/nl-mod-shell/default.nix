{
  config,
  inputs,
  lib,
  options,
  pkgs,
  ...
}:

{
  imports = [
    inputs.self.homeModules.nl-mod-unmanaged
    ./atuin.nix
    ./sh-bash.nix
    ./sh-fish.nix
    ./sh-zsh
  ];

  programs = {
    bat.enable = true;

    direnv = {
      enable = true;
      enableZshIntegration = true;
    };

    eza = {
      enable = true;
      enableZshIntegration = false;
      extraOptions = [ "--group-directories-first" ];
    };

    fzf = lib.mergeAttrsList [
      {
        enable = true;
        enableZshIntegration = true;
        defaultOptions = [
          "--height 40%"
          "--reverse"
          "--border"
        ];
      }
      (lib.optionalAttrs (lib.hasAttrByPath [ "programs" "fzf" "historyWidget" "command" ] options) {
        # Atuin owns history search when this Home Manager release can disable it.
        historyWidget.command = "";
      })
    ];

    less = {
      enable = true;
      options = [
        "-g"
        "-i"
        "-M"
        "-R"
        "-S"
        "-w"
        "-z-4"
      ];
    };

    mise = {
      enable = true;
      enableZshIntegration = true;
    };

    vivid = {
      enable = true;
      enableZshIntegration = true;
      colorMode = "24-bit";
      activeTheme = "one-dark";
    };

    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };
  };

  home.packages = [
    pkgs.dnsutils
    (inputs.self.mkPackagesFor pkgs).opn
  ];

  home.sessionPath = [
    "${config.home.homeDirectory}/bin"
    "${config.home.homeDirectory}/.local/bin"
    "/usr/local/bin"
    "/usr/local/sbin"
  ];

  home.sessionVariables = import ./session-variables.nix { inherit pkgs; };
}
