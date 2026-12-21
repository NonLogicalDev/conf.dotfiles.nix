{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-suite-env-base
    nl-suite-env-dev
    nl-suite-env-extra
    nl-suite-graphical
    ./home/local-tools.nix
    ./home/commands.nix
    ./home/terminals
    ./home/vim
    ./home/vifm
    ./home/vscode
  ];

  home.stateVersion = "25.05";
  programs.home-manager.enable = true;

  nl-mod-scm.identity = {
    name = "Oleg Utkin";
    email = "hello@nonlogical.net";
    slug = "oleg.utkin";
  };
}
