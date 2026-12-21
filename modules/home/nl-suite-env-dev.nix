{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-cli-direnv
    nl-cli-jujutsu
    nl-cli-mise
    nl-cli-neovim
  ];
}
