{ inputs, ... }:

{
  imports = [
    inputs.self.homeModules.nl-core
    inputs.self.homeModules.nl-suite-env-base
    inputs.self.homeModules.nl-suite-env-dev
    inputs.self.homeModules.nl-suite-env-extra
    inputs.self.homeModules.nl-suite-graphical
    ./home/local-tools.nix
    ./home/commands.nix
    ./home/terminals
    ./home/vim
    ./home/vifm
    ./home/vscode
  ];

  nl-scm-identity = {
    name = "Oleg Utkin";
    email = "hello@nonlogical.net";
    slug = "oleg.utkin";
  };
}
