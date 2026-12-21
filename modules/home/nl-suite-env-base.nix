{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-mod-scm
    nl-mod-shell
  ];

  programs.btop.enable = true;
}
