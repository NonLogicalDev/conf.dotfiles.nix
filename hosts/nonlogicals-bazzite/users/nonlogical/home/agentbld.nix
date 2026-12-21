{ config, inputs, ... }:

{
  imports = [ inputs.agentbld.homeModules.default ];

  programs.agentbld = {
    enable = true;

    configurations.default = {
      sectionsDirs = [
        "${config.home.homeDirectory}/Projects/remote/github.com/NonLogicalDev/conf.agents/sections"
      ];

      profiles.default = {
        modes.codex.plugin = "skills";
        modes.opencode = { };
        renderDir = "${config.xdg.stateHome}/agentbld-preview";
      };
    };

    # Preview both tools without changing the live generation or installed skills.
    activations = [
      { configuration = "default"; sync = false; }
    ];
  };
}
