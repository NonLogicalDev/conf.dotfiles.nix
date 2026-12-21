{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-mod-fonts
    nl-app-wezterm
  ];
}
