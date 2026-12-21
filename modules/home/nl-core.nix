{ ... }:

{
  # Each host selects its own suites. Only register the shared configuration options here.
  imports = [ ./nl-unmanaged ];

  # Let Home Manager manage itself for profiles that are activated outside a
  # larger NixOS/nix-darwin system switch. This keeps standalone HM profiles and
  # Darwin-integrated profiles using the same base module.
  programs.home-manager.enable = true;

  # Home Manager state version is intentionally pinned at the migration start
  # line. Bump only when intentionally accepting changed HM defaults.
  home.stateVersion = "25.05";
}
