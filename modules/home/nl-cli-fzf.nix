{ lib, options, ... }:

{
  programs.fzf = lib.mergeAttrsList [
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
}
