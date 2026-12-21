# AGENTS.md - dotfiles-nix

Read this file before editing the repo. This project manages user and system profiles with Nix. The local Mac cutover uses standalone Home Manager with Determinate Nix.

## Migration Memory

- Take small, reviewable steps.
- Prefer explicit ownership over clever abstraction.
- Keep migration reversible until each slice is proven.
- Do not move secrets into the repo.
- Do not rewrite working config just because it looks messy.
- The repo was bootstrapped with an empty `INIT` commit, followed by README and `$Tasker_Plan` scaffolding.
- Use the standalone `nonlogical@nonlogicals-mbp` Home Manager profile for the local Mac. Read the latest cutover plan before changing deployed ownership. Preserve mutable application data and user-written shell/Git settings outside managed include blocks.
- Preserve the separately pinned Jujutsu version when changing package inputs; downgrading an active repository tool is not an incidental dotfile update.
- Do not treat activation DRY_RUN as read-only: the custom mutable-file bridges currently execute writes directly. Build and inspect generated files before live activation.

## Project Rules

- Use `numtide/blueprint` directly as the flake output mapper.
- Do not add `flake-parts`.
- Do not migrate real dotfiles before inventorying Dotter ownership and current behavior.
- Treat existing dotfiles as behavioral source material, not as target structure. Prefer idiomatic Home Manager/Nix options and small companion files over exact copies, preserved ordering, or large literal config strings.
- Keep shared modules free of personal host/user constants unless the value is genuinely shared.
- Set `home.stateVersion` and `programs.home-manager.enable` in each host’s Home Manager profile. Each suite imports the modules it uses.
- Do not create fake hosts. Add `hosts/<host>/configuration.nix`, `darwin-configuration.nix`, or `system-configuration.nix` only for real machines.

## Blueprint Layout

Use Blueprint's folders by what they produce:

- Use `packages/nl-<category>-<name>` for collections and artifacts. Keep the command name for packages that provide one executable, such as `opn` and `vcs-checkpoint-msg`.
- Under `modules/home/`, use `nl-cli-<name>` for terminal programs, `nl-app-<name>` for graphical apps and `nl-mod-<name>` for shared settings such as fonts and shells.
- Keep utilities that form the shared shell environment in `nl-mod-shell/`. Use `nl-cli-*` for standalone terminal apps with custom settings. Enable apps that use their defaults directly in the suite.
- Give every `nl-mod-*` module a directory with a `default.nix` entry point. For CLI and graphical apps, use a single `.nix` file unless the app needs companion files.
- Give each version control system a `nl-mod-scm/vcs-<name>/default.nix` entry point. Define identity options and the checkpoint helper in `nl-mod-scm/default.nix`. Store shared author identities in `lib/nl-scm/identities.nix`.
- Name source control configuration fragments `cfg-*.nix`. Keep Bash alias builders in each VCS directory’s `lib/default.nix` and scripts in `lib/aliases/`.
- Keep native aliases and shorthand mappings in Nix. For shell aliases, write a documented `cmd_<full_name>` function per command. Call `main` only when running the script directly so it can also be sourced.
- Each `nl-suite-<name>.nix` selects modules from `inputs.self.homeModules`. Keep program settings and dependencies in the modules that use them.
- `modules/darwin/`, `modules/nixos/`, and `modules/system-manager/` contain shared system modules.
- `hosts/<host>/` contains host-specific system facts.
- `hosts/<host>/users/<username>/home-configuration.nix` contains the per-user Home Manager enablement choices for that host.
- `hosts/<host>/users/<username>/home/<program>.nix` contains per-app user config when one file is enough.
- `hosts/<host>/users/<username>/home/<program>/default.nix` contains per-app user config when the app needs sibling files.
- `lib/` contains Nix-native helper functions and data that do not produce artifacts by themselves.

Group reusable Nix helpers by namespace in `lib/` and export them through `lib/default.nix`. For example, `lib/nl-home/managed-block.nix` provides `inputs.self.lib.nl-home.managedBlock`.

## Package And Module Boundaries

- Keep package derivations under `packages/`. Keep their Home Manager configuration under `modules/home/`.
- Use one module for related options such as `programs.nl-unmanaged`. Keep each program’s implementation separate.
- `hosts/<host>/users/<username>/home-configuration.nix` should choose what to enable for that user on that host; reusable behavior belongs in modules.
- Host-user app configuration belongs under `hosts/<host>/users/<username>/home/<program>.nix`, or under `hosts/<host>/users/<username>/home/<program>/default.nix` when the program needs companion files.
- `users.users.<name>.home` is a nix-darwin system option and belongs in the Darwin host layer, not inside Home Manager modules.
- In this Blueprint flake's module graph, `inputs` is available in submodules. Use `inputs.self.lib.*` for repo-local helpers instead of deep relative imports such as `../../../../lib/...`.
- Do not use `_module.args` merely to thread repo-local helper libraries into submodules when `inputs.self.lib.*` is available.

## Validation

- Run `nix flake check` after changing Nix files.
- For documentation-only changes, a quick `nix flake check` is still preferred when cheap.
- Update the active plan in [docs/plans](docs/plans/) when changing project conventions or migration scope.
