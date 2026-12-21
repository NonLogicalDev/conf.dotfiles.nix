# Bazzite profile migration

The local Bazzite owner keeps private recovery details in `~/.agents-home/plans/theme-007-bazzite-local-environment/` under plan 04, **Adopt Nix dotfiles**. The owner register is in `~/.agents-home/plans/OWNERS.md`.

The `nonlogical@nonlogicals-bazzite` profile uses the Base, Dev and Extra environment suites and native VSCodium preferences. Build and inspect the activation package before changing live configuration. Preserve Dotter sources and conflicting targets in a dated recovery location before activation. Host activation and recovery verification are tracked in the canonical plan.

The profile was activated on 2026-10-18 and the ordinary Home Manager switch command was verified. Full x86_64-linux flake checks, native shell startup, Neovim startup, generated VSCodium preferences, LM Studio desktop syntax, and local-only Atuin binding passed. Legacy Dotter links were detached while its source checkout and local edits were retained. The canonical completed plan contains private recovery details.

## OpenCode server integration

Plan 06, **OpenCode server startup and hostname**, tracks declarative ownership of the existing server unit and default pairing URLs using bazzite.test. Existing server credentials and provider configuration remain app-managed.

## Unattended desktop startup

Plan 07, **Unattended AI startup**, tracks the approved automatic Plasma login with startup screen locking. The local `~/.agents-home/tools/setup-appimages.py` script installs ChatGPT and LM Studio autostart entries. Home Manager owns KDE's `LockOnStart` and `RequirePassword` settings. Bazzite's active Plasma Login Manager owns the system login policy in `/etc/plasmalogin.conf`; Home Manager does not manage that root-owned file. Its explicit `[Autologin]` keys are `User=nonlogical`, `Session=plasma`, `Relogin=false`. SDDM configuration is inactive on this host.

The login policy is applied separately after the user profile is built and activated. Keep a backup of the original system file before changing it. Do not restart the display manager to test this change: observe a separately authorized normal boot. The canonical plan records recovery paths and distinguishes application launch from authenticated readiness when a wallet may still be locked.

## VSCodium extensions

The [Bazzite VSCodium module](../../hosts/nonlogicals-bazzite/users/nonlogical/home/vscodium.nix) registers [Exact Contract](../../packages/nl-editor-exact-contract-vsix.nix) through the native editor's CLI on activation when the pinned version is missing. VSCodium keeps its extension index and all other extensions. The VSIX comes from Expo's [exact2-final release](https://github.com/expo/exact/tree/exact2-final/editors/vscode). The optional Contract compiler and TypeScript content mapper are outside this configuration.

Check the registration with `codium --list-extensions --show-versions | grep '^exact.exact-contract@'`. To remove it permanently, remove the activation step before running `codium --uninstall-extension exact.exact-contract`. Rolling back the profile alone leaves the registered extension in place.

## Agent skill sync

The [Bazzite agentbld module](../../hosts/nonlogicals-bazzite/users/nonlogical/home/agentbld.nix) uses the `sections/` directory from [conf.agents](https://github.com/NonLogicalDev/conf.agents). The `conf-agents` input is a non-flake repository pinned in `flake.lock`. Run `nix flake update conf-agents` to refresh the pin.

To test a sibling checkout for one build, run this from the root of `conf.dotfiles.nix`.

```bash
home-manager build --flake '.#nonlogical@nonlogicals-bazzite' \
  --override-input conf-agents "git+file://$(realpath ../conf.agents)" \
  --no-write-lock-file
```

The override includes edits to tracked files. Stage new files in `conf.agents` before building. To activate the local checkout, replace `build` with `switch`. The next switch without the override syncs the pinned revision again.

Home Manager captures the sections at build time. On activation, agentbld renders a generation under `~/.local/state/agentbld` and syncs the Codex skillset plugin and OpenCode standalone skills. The module uses the existing `/var/home` paths because agentbld identifies each destination by its absolute path.

Personal sections use the ordinary list order in `configurations.default`. A work module can append its own directory with `programs.agentbld.configurations.default.sectionsDirs = lib.mkOrder 1200 [ ./sections ];`. Both tools receive the combined sources.

The first live switch used the local checkout. All 85 Codex and 94 OpenCode skill files matched the generated files.
