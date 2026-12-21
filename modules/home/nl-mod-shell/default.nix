{ config, inputs, pkgs, ... }:

{
  imports = [
    inputs.self.homeModules.nl-unmanaged
    ./sh-bash.nix
    ./sh-fish.nix
    ./sh-zsh
  ];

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
