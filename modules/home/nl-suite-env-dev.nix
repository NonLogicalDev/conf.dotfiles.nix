{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-cli-neovim
  ];
}
