# Evaluate each suite with core and no other environment suite.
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
        homeModules.core
        suite
        {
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
  base = profile homeModules.suiteEnvironmentBase { dotfiles.scmIdentity = identity; };
  dev = profile homeModules.suiteEnvironmentDev {
    dotfiles.scmIdentity = mergeAttrsList [
      identity
      { slug = "testuser"; }
    ];
  };
  extra = profile homeModules.suiteEnvironmentExtra { };
  check =
    cfg: baseEnabled: devEnabled: extraEnabled:
    let
      p = cfg.programs;
    in
    assert p.git.enable == baseEnabled;
    assert p.bash.enable == baseEnabled;
    assert p.fish.enable == baseEnabled;
    assert p.zsh.enable == baseEnabled;
    assert p.atuin.enable == baseEnabled;
    assert p.btop.enable == baseEnabled;
    assert p.jujutsu.enable == devEnabled;
    assert (p.nixvim.enable or false) == devEnabled;
    assert p.mise.enable == devEnabled;
    assert p.direnv.enable == devEnabled;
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
