{ lib, pkgs, checkpoint }:

let
  inherit (import ./lib { inherit lib pkgs; }) hgAliasBashFile;
in
{
  checkpoint = lib.mkIf checkpoint (hgAliasBashFile { file = ./lib/aliases/checkpoint.bash; });
}
