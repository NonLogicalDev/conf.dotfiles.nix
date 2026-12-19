---
date: 2026-12-19
status: in-progress
subject: split-environment-suites
---

# Split the environment suites

Let hosts select the shell and Git, development tools, and terminal multiplexers independently. Preserve the existing Bazzite, macOS and integration profiles by importing all three suites.

- Put shell configuration, Git, Atuin and btop in `suiteEnvironmentBase`.
- Put Jujutsu, Neovim, direnv and mise in `suiteEnvironmentDev`. Keep Neovim session variables with the editor.
- Put tmux and Zellij in `suiteEnvironmentExtra`.
- Share the source-control identity across Git and Jujutsu. Keep the Bazzite fzf-tab override and tmux settings.
- Verify individual suites and compare the complete profiles against the original configuration.
