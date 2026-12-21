{ config, inputs, ... }:

let
  # agentbld identifies existing targets by their absolute paths on Bazzite.
  home = "/var/home/${config.home.username}";
in
{
  imports = [ inputs.agentbld.homeModules.default ];

  programs.agentbld = {
    enable = true;

    configurations.default = {
      sectionsDirs = [ "${inputs.conf-agents}/sections" ];

      profiles.default = {
        modes.codex.plugin = "skills";
        modes.opencode = { };

        renderDir = "${home}/.local/state/agentbld";
        codexDir = "${home}/.codex";
        codexMarketplaceHome = "${home}/.agents/plugins";
        opencodeDir = "${home}/.config/opencode";
      };
    };

    activations = [
      { configuration = "default"; sync = true; }
    ];
  };
}
