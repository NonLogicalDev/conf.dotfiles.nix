{
  description = "Personal Nix-managed user and system profiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs?ref=nixos-unstable";

    # Keep the Mac's existing Jujutsu version while the main package set stays pinned.
    nixpkgs-jujutsu.url = "github:NixOS/nixpkgs/279b4a8275f032c566576b3f181fa0f27197f588";

    blueprint.url = "github:numtide/blueprint";
    blueprint.inputs.nixpkgs.follows = "nixpkgs";

    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    conf-agents = {
      url = "github:NonLogicalDev/conf.agents";
      flake = false;
    };

    agentbld.url = "github:NonLogicalDev/tool.agentbld/v0.2.0";
    agentbld.inputs.nixpkgs.follows = "nixpkgs";
    agentbld.inputs.home-manager.follows = "home-manager";

    nixvim.url = "github:nix-community/nixvim";
    nixvim.inputs.nixpkgs.follows = "nixpkgs";

    nix-darwin.url = "github:nix-darwin/nix-darwin";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";

    system-manager.url = "github:numtide/system-manager";
    system-manager.inputs.nixpkgs.follows = "nixpkgs";
  };

  outputs =
    inputs:
    let
      outputs = inputs.blueprint { inherit inputs; };
    in
    inputs.nixpkgs.lib.mergeAttrsList [
      outputs
      {
        homeModules = builtins.mapAttrs (
          _name: module:
          if builtins.isString module || builtins.isPath module then
            {
              _file = toString module;
              imports = [ module ];
            }
          else
            module
        ) outputs.homeModules;
      }
    ];
}
