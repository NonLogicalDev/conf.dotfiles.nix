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
  dev = profile homeModules.nl-suite-env-dev { };
  scm = profile homeModules.nl-mod-scm { nl-mod-scm.identity = identity; };
  extra = profile homeModules.nl-suite-env-extra { };
  optionalVcs = profile homeModules.nl-mod-scm {
    nl-mod-scm = {
      inherit identity;
      vcs-git.enable = false;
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
    nl-mod-scm.vcs-git.enable = false;
  };
  checkScm =
    cfg: gitEnabled:
    let
      p = cfg.programs;
    in
    assert p.git.enable == gitEnabled;
    assert (p.nl-unmanaged.git.enable or false) == gitEnabled;
    assert !p.jujutsu.enable;
    assert !p.mercurial.enable;
    assert !p.sapling.enable;
    assert !(builtins.elem "vcs-checkpoint-msg" (map (pkg: pkg.name) cfg.home.packages));
    assert gitEnabled -> !(pkgs.lib.hasInfix "checkpoint =" cfg.xdg.configFile."git/config".text);
    cfg.home.activationPackage.drvPath;
  check =
    cfg: baseEnabled: devEnabled: extraEnabled:
    let
      p = cfg.programs;
    in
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
    assert (p.nixvim.enable or false) == devEnabled;
    assert ((cfg.home.sessionVariables.EDITOR or null) == "nvim") == devEnabled;
    assert p.tmux.enable == extraEnabled;
    assert p.zellij.enable == extraEnabled;
    checkScm cfg baseEnabled;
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
  scmDefault = checkScm scm true;
  scmDisabled = checkScm overridden false;
}
