# dotfiles-nix

This repo is the slow reboot of my user profile management: move from a Dotter-controlled garden of chaos to a Nix-managed profile that is understandable, reversible, and boring to operate.

The goal is not to port everything at once. The first phase is inventory and boundaries:

- Identify what Dotter currently owns.
- Separate machine-specific state from portable user profile configuration.
- Decide which parts belong in Nix, which parts should stay as app state, and which parts should be deleted.
- Introduce Nix modules only after the current behavior is understood.

The flake is Blueprint-native and is intended to grow into three system-profile targets over time:

- `nix-darwin` for macOS machines.
- NixOS for full Nix-managed hosts.
- `system-manager` for non-NixOS systems where Nix should manage selected system state.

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

## Integration Harnesses

- `integration/test-suite/` contains a container integration harness that
  activates `suiteDeveloperBase` for a clean Linux test user named `testuser`.
  It uses `Containerfile`, `compose.yml`, and `Justfile` so Docker is only the
  default runtime, not part of the file layout. It runs the normal Home Manager
  CLI against the Blueprint standalone profile
  `testuser@integration-test-suite`, defined at
  `hosts/integration-test-suite/users/testuser/home-configuration.nix`. Run
  `just -f integration/test-suite/Justfile up`, then inspect it with `just -f
  integration/test-suite/Justfile exec`.

## Bazzite Activation

The `nonlogical@nonlogicals-bazzite` standalone Home Manager profile targets the existing x86_64 Linux Bazzite desktop. It imports `core` and `suiteDeveloperBase` and manages the native RPM VSCodium preferences without installing another editor package.

Build and inspect the generated files first:

```sh
nix build '.#legacyPackages.x86_64-linux.homeConfigurations."nonlogical@nonlogicals-bazzite".activationPackage' --out-link /tmp/nonlogicals-bazzite-home
```

Before the first activation, preserve existing managed paths and detach conflicting Dotter hooks and links. Then activate through Home Manager:

```sh
home-manager switch --flake '.#nonlogical@nonlogicals-bazzite'
```

The shell and Git bridges keep conventional startup files mutable. VSCodium settings and keybindings are generated from `hosts/nonlogicals-bazzite/users/nonlogical/home/vscodium.nix`; edit that module and switch the profile to change them. Existing extensions and application state remain in their native locations. The profile also starts LM Studio from its Gear Lever AppImage when the graphical desktop session begins. See [.agents-plans/bazzite-migration.md](.agents-plans/bazzite-migration.md) for the local activation and recovery record.

## OpenCode server access

The Bazzite profile manages `opencode.service` for the existing shared background server. User lingering allows its enabled user unit to start at boot before desktop login. The native OpenCode installation retains its credentials, provider settings, and LAN listener.

Run `opencode pair` to generate a one-time sign-in link and QR code using `http://bazzite.test:49374`. The host's Nix-managed CLI entry point supplies the supported `pair --url` flag by default and renders a standard QR containing the complete one-time sign-in URL. Scan it with a normal phone camera to sign in through a browser; no OpenCode app is needed. Explicit `--url` and `--remote` choices are preserved, and help requests pass through unchanged. Other commands continue to use the installed native executable. Client devices must resolve `bazzite.test` to this machine's LAN address.
