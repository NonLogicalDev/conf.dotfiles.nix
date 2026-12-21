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
  base = profile homeModules.nl-suite-env-base { nl-mod-scm.identity = identity; };
  dev = profile homeModules.nl-suite-env-dev {
    nl-mod-scm.identity = mergeAttrsList [
      identity
      { slug = "testuser"; }
    ];
  };
  extra = profile homeModules.nl-suite-env-extra { };
  optionalVcs = profile homeModules.nl-mod-scm {
    nl-mod-scm = {
      inherit identity;
      vcs-mercurial.enable = true;
      vcs-sapling.enable = true;
    };
  };
  checkpoints = profile homeModules.nl-mod-scm {
    nl-mod-scm = {
      identity = mergeAttrsList [
        identity
        { slug = "testuser"; }
      ];
      vcs-git.enable = true;
      vcs-jujutsu.enable = true;
      vcs-mercurial.enable = true;
      vcs-sapling.enable = true;
      vcs-checkpoint-msg.enable = true;
    };
  };
  overridden = profile {
    imports = with homeModules; [
      nl-suite-env-base
      nl-suite-env-dev
    ];
  } {
    nl-mod-scm = {
      vcs-git.enable = false;
      vcs-jujutsu.enable = false;
      vcs-checkpoint-msg.enable = false;
    };
  };
  check =
    cfg: baseEnabled: devEnabled: extraEnabled:
    let
      p = cfg.programs;
    in
    assert (p.nl-unmanaged.git.enable or false) == baseEnabled;
    assert (builtins.elem "vcs-checkpoint-msg" (map (pkg: pkg.name) cfg.home.packages)) == baseEnabled;
    assert !p.mercurial.enable;
    assert !p.sapling.enable;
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
  checkpoints =
    assert pkgs.lib.hasInfix "checkpoint =" checkpoints.xdg.configFile."git/config".text;
    assert checkpoints.programs.jujutsu.settings.aliases ? checkpoint;
    assert checkpoints.programs.mercurial.aliases ? checkpoint;
    assert checkpoints.programs.sapling.aliases ? checkpoint;
    assert !(dev.programs.jujutsu.settings.aliases ? checkpoint);
    assert !(optionalVcs.programs.mercurial.aliases ? checkpoint);
    assert !(optionalVcs.programs.sapling.aliases ? checkpoint);
    checkpoints.home.activationPackage.drvPath;
  optionalVcs =
    assert !optionalVcs.programs.git.enable;
    assert !optionalVcs.programs.jujutsu.enable;
    assert builtins.all (name:
      let
        program = optionalVcs.programs.${name};
      in
      program.enable && program.iniContent.ui.username == "${identity.name} <${identity.email}>"
    ) [ "mercurial" "sapling" ];
    optionalVcs.home.activationPackage.drvPath;
  scmDisabled =
    assert !overridden.programs.git.enable;
    assert !overridden.programs.nl-unmanaged.git.enable;
    assert !overridden.programs.jujutsu.enable;
    assert !(builtins.elem "vcs-checkpoint-msg" (map (pkg: pkg.name) overridden.home.packages));
    overridden.home.activationPackage.drvPath;
}
