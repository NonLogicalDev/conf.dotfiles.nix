{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-cli-tmux
    nl-cli-zellij
  ];
}
