{ inputs, ... }:

{
  imports = with inputs.self.homeModules; [
    nl-cli-vcs-checkpoint-msg
    nl-cli-atuin
    nl-cli-bat
    nl-cli-btop
    nl-cli-eza
    nl-cli-fzf
    nl-cli-git-unmanaged
    nl-cli-less
    nl-cli-vivid
    nl-cli-zoxide
    nl-mod-shell
  ];
}
