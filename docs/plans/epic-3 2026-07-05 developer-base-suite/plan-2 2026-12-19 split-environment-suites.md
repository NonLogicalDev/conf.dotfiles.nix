---
date: 2026-12-19
status: complete
subject: split-environment-suites
---

# Split the environment suites

Let hosts select the shell and Git, development tools, and terminal multiplexers independently. Preserve the existing Bazzite, macOS and integration profiles by importing all three suites.

- Put shell configuration, Git, Atuin and btop in `suiteEnvironmentBase`.
- Put Jujutsu, Neovim, direnv and mise in `suiteEnvironmentDev`. Keep Neovim session variables with the editor.
- Put tmux and Zellij in `suiteEnvironmentExtra`.
- Share the source-control identity across Git and Jujutsu. Keep the Bazzite fzf-tab override and tmux settings.
- Verify individual suites and compare the complete profiles against the original configuration.

Use `lib.mergeAttrsList` for Nix attribute sets and `builtins.concatLists` for lists. Preserve precedence and ordering, including shell file placement overrides. Leave embedded programs and templates in their own languages.

## Verification

Each suite passed standalone Linux evaluation with core. Both Linux profiles built successfully. Their executable targets and generated files matched the original profiles after accounting for the changed profile and manual cache paths. Package order changed when shell utilities and Jujutsu moved into separate suites.

The Apple Silicon profile evaluated with the same package names, file targets, session variables and Git settings after accounting for the developer-commands store path. No Darwin build or live activation was performed.

The full x86_64-linux flake check passed after the test fixtures started using the running Bash interpreter. Global Just execution and completion tests passed in Bash, Fish and Zsh.
