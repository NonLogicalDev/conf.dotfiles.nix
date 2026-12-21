{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-cli-jujutsu
    nl-cli-neovim
  ];
}
