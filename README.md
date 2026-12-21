# dotfiles-nix

This repository manages the development environment through Home Manager. The local Mac uses the standalone `nonlogical@nonlogicals-mbp` profile with Determinate Nix. Terminal applications and mutable application data remain installed and stored separately from their Nix-managed preferences.

## Local workflow

From this checkout:

```sh
home-manager switch --flake .#nonlogical@nonlogicals-mbp
nix flake check
```

To build and inspect a profile before activating it:

```sh
nix build '.#homeConfigurations."nonlogical@nonlogicals-mbp".activationPackage'
```

The host profile composes the three environment suites with local terminal/editor preferences, personal helper commands, existing tool paths, and an independently pinned Jujutsu version. Shell and Git entrypoints remain editable through the repository's managed include blocks. Changes to durable settings belong in the Nix modules.

The Darwin scaffold is retained for future system management; it is not the activation entrypoint on this Determinate-managed Mac. Other existing Nix profile packages remain installed independently unless Home Manager owns the same package.

## Layout

- Use `packages/nl-<category>-<name>` for collections and artifacts. Keep the command name for packages that provide one executable, such as `opn` and `vcs-checkpoint-msg`.
- Under `modules/home/`, use `nl-cli-<name>` for terminal programs, `nl-app-<name>` for graphical apps and `nl-mod-<name>` for shared settings such as fonts and shells.
- Give every `nl-mod-*` module a directory with a `default.nix` entry point. For CLI and graphical apps, use a single `.nix` file unless the app needs companion files.
- Each `nl-suite-<name>.nix` selects modules from `inputs.self.homeModules`. Keep program settings and dependencies in the modules that use them.
- `modules/darwin/`, `modules/nixos/`, and `modules/system-manager/` contain shared system modules.
- `hosts/<host>/` contains host-specific system facts.
- `hosts/<host>/users/<username>/home-configuration.nix` contains the per-user Home Manager enablement choices for that host.
- `hosts/<host>/users/<username>/home/<program>.nix` contains per-app user config when one file is enough.
- `hosts/<host>/users/<username>/home/<program>/default.nix` contains per-app user config when the app needs sibling files.
- `lib/` contains Nix-native helper functions and data that do not produce artifacts by themselves.

[nl-mod-shell](modules/home/nl-mod-shell/default.nix) configures Bash, Fish, Zsh and their shared environment. It includes Atuin, bat, direnv, eza, fzf, less, mise, vivid and zoxide.

The shell module and [nl-mod-scm](modules/home/nl-mod-scm/default.nix) import [nl-unmanaged](modules/home/nl-unmanaged/default.nix) to keep shell and Git files editable.

Import [nl-cli-just-global](modules/home/nl-cli-just-global/README.md) separately to define commands under `programs.nl-global-just`.

## Environment suites

Each profile sets `home.stateVersion` and `programs.home-manager.enable` and selects its own suites.

| Home Manager module | Tools |
| --- | --- |
| [nl-suite-env-base](modules/home/nl-suite-env-base.nix) | Shell environment, btop, Git and vcs-checkpoint-msg |
| [nl-suite-env-dev](modules/home/nl-suite-env-dev.nix) | Jujutsu and Neovim |
| [nl-suite-env-extra](modules/home/nl-suite-env-extra.nix) | tmux and Zellij |
| [nl-suite-graphical](modules/home/nl-suite-graphical.nix) | Fonts and WezTerm |

The [Bazzite profile](hosts/nonlogicals-bazzite/users/nonlogical/home-configuration.nix) disables `nl-suite-env-base.shell.fzfTab.enableNativeModule` for the system Zsh.

## Source control

Each component of [nl-mod-scm](modules/home/nl-mod-scm/default.nix) defaults to off. The base suite enables Git and the checkpoint helper. The dev suite enables Jujutsu. Sapling and Mercurial stay off until a profile enables them. A profile can override any switch.

```nix
nl-mod-scm = {
  identity = {
    name = "Test User";
    email = "testuser@example.test";
    slug = "testuser";
  };
  vcs-git.enable = true;
  vcs-jujutsu.enable = true;
  vcs-mercurial.enable = false;
  vcs-sapling.enable = false;
  vcs-checkpoint-msg.enable = true;
};
```

The version control systems share the author name and email. Jujutsu also uses the slug for its bookmark namespace.

To add a system, define its enable option and settings in `nl-mod-scm/vcs-<name>/default.nix` and import the directory in `nl-mod-scm/default.nix`.

### Checkpoints

With `vcs-checkpoint-msg` enabled, each selected tool provides `checkpoint`. Run `git checkpoint`, `jj checkpoint`, `hg checkpoint` or `sl checkpoint` to save the whole working tree locally. Git rebuilds the index, including partially staged files. Jujutsu starts a new working copy. Mercurial and Sapling include additions and deletions.

Use a quoted note such as `git checkpoint "before refactoring"` or omit it for a timestamp. The role defaults to `manual`. Use `--role agent` to change it.

Each VCS keeps its checkpoint script in `lib/aliases/checkpoint.bash`. Keep native aliases in Nix. For shell aliases, map a shorthand to a full command name in `cfg-*.nix`. For example, `jj sqp` runs `jj-aliases.sh squash_into_parent`, which calls `cmd_squash_into_parent`. Git and StGit use the same pattern in `git-aliases.sh` and `stg-aliases.sh`.

## Integration Harnesses

- `integration/test-suite/` contains a container integration harness that
  activates the three environment suites for a clean Linux test user named `testuser`.
  It uses `Containerfile`, `compose.yml`, and `Justfile` so Docker is only the
  default runtime, not part of the file layout. It runs the normal Home Manager
  CLI against the Blueprint standalone profile
  `testuser@integration-test-suite`, defined at
  `hosts/integration-test-suite/users/testuser/home-configuration.nix`. Run
  `just -f integration/test-suite/Justfile up`, then inspect it with `just -f
  integration/test-suite/Justfile exec`.

## Bazzite Activation

The `nonlogical@nonlogicals-bazzite` standalone Home Manager profile targets the existing x86_64 Linux Bazzite desktop. It imports all three environment suites and manages the native RPM VSCodium preferences without installing another editor package.

Build and inspect the generated files first:

```sh
nix build '.#legacyPackages.x86_64-linux.homeConfigurations."nonlogical@nonlogicals-bazzite".activationPackage' --out-link /tmp/nonlogicals-bazzite-home
```

Before the first activation, preserve existing managed paths and detach conflicting Dotter hooks and links. Then activate through Home Manager:

```sh
home-manager switch --flake '.#nonlogical@nonlogicals-bazzite'
```

The shell and Git bridges keep conventional startup files mutable. VSCodium settings and keybindings are generated from `hosts/nonlogicals-bazzite/users/nonlogical/home/vscodium.nix`; edit that module and switch the profile to change them. Existing extensions and application state remain in their native locations. See the [Bazzite migration record](docs/plans/bazzite-migration.md) for activation, startup and recovery details.

## OpenCode server access

The Bazzite profile manages `opencode.service` for the existing shared background server. User lingering allows its enabled user unit to start at boot before desktop login. The native OpenCode installation retains its credentials, provider settings, and LAN listener.

Run `opencode pair` to generate a one-time sign-in link and QR code using `http://bazzite.test:49374`. The host's Nix-managed CLI entry point supplies the supported `pair --url` flag by default and renders a standard QR containing the complete one-time sign-in URL. Scan it with a normal phone camera to sign in through a browser; no OpenCode app is needed. Explicit `--url` and `--remote` choices are preserved, and help requests pass through unchanged. Other commands continue to use the installed native executable. Client devices must resolve `bazzite.test` to this machine's LAN address.
