{ lib, ... }:

{
  # Preserve this host's Dotter override: tmux copy operations can update the
  # terminal clipboard, while OSC 52 writes from applications inside tmux cannot.
  programs.tmux.extraConfig = lib.mkAfter ''
    set -g set-clipboard external
  '';
}
