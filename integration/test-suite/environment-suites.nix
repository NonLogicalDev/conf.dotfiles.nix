# Evaluate each environment suite independently.
let
  flake = builtins.getFlake (toString ../..);
  inherit (flake.inputs.nixpkgs.lib) mergeAttrsList;
  inputs = mergeAttrsList [
    flake.inputs
    { self = flake; }
  ];
  pkgs = inputs.nixpkgs.legacyPackages.${builtins.currentSystem};
  inherit (flake) homeModules;
  profile =
    suite: settings:
    (inputs.home-manager.lib.homeManagerConfiguration {
      inherit pkgs;
      extraSpecialArgs = { inherit inputs; };
      modules = [
        suite
        {
          home.stateVersion = "25.05";
          programs.home-manager.enable = true;
          home.username = "testuser";
          home.homeDirectory = "/home/testuser";
        }
        settings
      ];
    }).config;

  identity = {
    name = "Test User";
    email = "testuser@example.test";
  };
  base = profile homeModules.nl-suite-env-base { nl-scm-identity = identity; };
  dev = profile homeModules.nl-suite-env-dev {
    nl-scm-identity = mergeAttrsList [
      identity
      { slug = "testuser"; }
    ];
  };
  extra = profile homeModules.nl-suite-env-extra { };
  check =
    cfg: baseEnabled: devEnabled: extraEnabled:
    let
      p = cfg.programs;
    in
    assert (p ? nl-unmanaged) == baseEnabled;
    assert p.git.enable == baseEnabled;
    assert p.bash.enable == baseEnabled;
    assert p.fish.enable == baseEnabled;
    assert p.zsh.enable == baseEnabled;
    assert builtins.all (name: p.${name}.enable == baseEnabled) [
      "atuin"
      "bat"
      "direnv"
      "eza"
      "fzf"
      "less"
      "mise"
      "vivid"
      "zoxide"
    ];
    assert p.btop.enable == baseEnabled;
    assert p.jujutsu.enable == devEnabled;
    assert (p.nixvim.enable or false) == devEnabled;
    assert ((cfg.home.sessionVariables.EDITOR or null) == "nvim") == devEnabled;
    assert p.tmux.enable == extraEnabled;
    assert p.zellij.enable == extraEnabled;
    cfg.home.activationPackage.drvPath;
in
{
  base = check base true false false;
  dev = check dev false true false;
  extra = check extra false false true;
}
