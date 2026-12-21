{ lib, pkgs, checkpoint }:

let
  inherit (import ./lib { inherit lib pkgs; }) slAliasBashFile;
in
{
  checkpoint = lib.mkIf checkpoint (slAliasBashFile { file = ./lib/aliases/checkpoint.bash; });
}
