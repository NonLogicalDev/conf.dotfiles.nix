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

- `packages/<name>.nix` or `packages/<name>/default.nix` contains package derivations and other buildable artifacts.
- `modules/home/pkg<Name>.nix` or `modules/home/pkg<Name>/default.nix` contains lower-level Home Manager integrations for one program or package family, using camelCase after the `pkg` prefix.
- `modules/home/suite<Name>.nix` or `modules/home/suite<Name>/default.nix` contains higher-level Home Manager compositions that enable multiple programs or integrations together, using camelCase after the `suite` prefix.
- `modules/darwin/`, `modules/nixos/`, and `modules/system-manager/` contain shared system modules.
- `hosts/<host>/` contains host-specific system facts.
- `hosts/<host>/users/<username>/home-configuration.nix` contains the per-user Home Manager enablement choices for that host.
- `hosts/<host>/users/<username>/home/<program>.nix` contains per-app user config when one file is enough.
- `hosts/<host>/users/<username>/home/<program>/default.nix` contains per-app user config when the app needs sibling files.
- `lib/` contains Nix-native helper functions and data that do not produce artifacts by themselves.

## Environment suites

Import `homeModules.core` and select the suites needed by the host. Each suite works independently.

| Home Manager module | Tools |
| --- | --- |
| [suiteEnvironmentBase](modules/home/suiteEnvironmentBase/default.nix) | Bash, Fish, Zsh, shell utilities, Atuin, btop and Git |
| [suiteEnvironmentDev](modules/home/suiteEnvironmentDev/default.nix) | Jujutsu, Neovim, direnv and mise |
| [suiteEnvironmentExtra](modules/home/suiteEnvironmentExtra/default.nix) | tmux and Zellij |

Set `dotfiles.scmIdentity.name` and `dotfiles.scmIdentity.email` for Git or Jujutsu. Jujutsu also uses `dotfiles.scmIdentity.slug` for bookmark namespaces. The [Bazzite profile](hosts/nonlogicals-bazzite/users/nonlogical/home-configuration.nix) disables `dotfiles.suites.environmentBase.shell.fzfTab.enableNativeModule` for the system Zsh.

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

The `nonlogical@nonlogicals-bazzite` standalone Home Manager profile targets the existing x86_64 Linux Bazzite desktop. It imports `core` and all three environment suites and manages the native RPM VSCodium preferences without installing another editor package.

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
