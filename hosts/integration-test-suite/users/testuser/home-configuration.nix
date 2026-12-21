{
  inputs,
  lib,
  pkgs,
  ...
}:

{
  # Integration-only standalone Home Manager profile for the test-suite
  # container. Blueprint sees this path and exposes it as the profile
  # `testuser@integration-test-suite`.
  imports = with inputs.self.homeModules; [
    nl-suite-env-base
    nl-suite-env-dev
    nl-suite-env-extra
  ];

  home.stateVersion = "25.05";
  programs.home-manager.enable = true;

  # Containers used for profile inspection normally do not run systemd as pid 1.
  # On Linux, generate user units for inspection but do not try to switch or
  # start them during activation. On Darwin this option should disappear.
  systemd.user.startServices = lib.mkIf pkgs.stdenv.isLinux "suggest";

  nl-mod-scm.identity = {
    name = "Test User";
    email = "testuser@example.test";
    slug = "testuser";
  };
}
