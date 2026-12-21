---
date: 2026-12-21
status: complete
subject: namespace-nix-exports
---

# Namespace Nix exports

Use `nl-` for Home Manager modules, library namespaces, the command collection and the editor artifact. Keep existing executable names and the programs selected by each profile. Combine the unmanaged integrations behind one module with independent program options.

## Assumptions and conditions

- R1 | rule | human | chat-5e1cbae3c193 | The approved rename uses the nl prefix and programs.nl-unmanaged. The follow-up specifies sh-bash, sh-fish and sh-zsh for shell directories.
- R2 | rule | human | chat-5e1cbae3c193 | The follow-up permits unprefixed package names for opn and vcs-checkpoint-msg. Keep these names so their commands continue to match their package names. This narrows the original package rename in R1.
- C1 | condition | external | chat-5e1cbae3c193 | The [project rules](../../../AGENTS.md) require Blueprint and a flake check for changes to Nix files.
- R3 | rule | human | chat-5e1cbae3c193 | The follow-up removes the shared bootstrap module. The base suite imports the shell and Git integrations directly. Profiles retain their Home Manager settings.
- R4 | rule | human | chat-5e1cbae3c193 | Use `with inputs.self.homeModules;` on the profile import lists as requested in the follow-up.
- R5 | rule | human | chat-5e1cbae3c193 | Each suite selects modules in a single file. Use `nl-cli-*` for terminal programs including Git, Global Just and tmux. Use `nl-app-*` for graphical apps. Group the shells in `nl-mod-shell`. The shell and Git modules now own the imports from R3.
- R6 | rule | human | chat-5e1cbae3c193 | Every `nl-mod-*` export uses a directory with a `default.nix` entry point.
- R7 | rule | human | chat-5e1cbae3c193 | Group shell utilities in `nl-mod-shell`, including Atuin, bat, direnv, eza, fzf, less, mise, vivid and zoxide. This moves direnv and mise from the dev suite to the base suite.
- R8 | rule | human | chat-5e1cbae3c193 | Enable btop directly in the base suite because it uses the defaults.
- R9 | rule | human | chat-5e1cbae3c193 | Consolidate source control in `nl-mod-scm`. Define the shared identity in `default.nix` and allow profiles to select `vcs-git` and `vcs-jujutsu` independently.
- A1 | assumption | agent | chat-5e1cbae3c193 | Give `vcs-checkpoint-msg` its own switch and preserve the suite defaults.
- R10 | rule | human | chat-5e1cbae3c193 | Keep source control extensible. Add Sapling and Mercurial as optional modules, disabled by default.
- R11 | rule | human | chat-5e1cbae3c193 | Give each version control system a directory. Define the checkpoint helper directly in `nl-mod-scm/default.nix`.
- R12 | rule | human | chat-5e1cbae3c193 | Add checkpoint aliases for all four systems. Keep helpers local to each VCS and scripts under `lib/aliases/`. Use one script per tool for other Git, StGit and Jujutsu aliases. Name configuration fragments `cfg-*.nix`.
- R13 | rule | human | chat-5e1cbae3c193 | Keep native aliases in Nix. Only shell aliases use the Bash libraries. Map short names in configuration to documented `cmd_<full_name>` functions and guard the call to `main` when sourcing the files.
- R14 | rule | human | chat-5e1cbae3c193 | Enable only Git by default in `nl-mod-scm`. Jujutsu, Mercurial, Sapling and the checkpoint helper require explicit opt-in. This supersedes the suite defaults in A1 and R9.
- R15 | rule | human | chat-5e1cbae3c193 | Use `nl-mod-unmanaged` for the module and `sh-*.nix` for its shell files. Document both it and `nl-mod-scm` in their own READMEs.
- R16 | rule | human | chat-5e1cbae3c193 | Use the same library identity for Bazzite and the MacBook Pro, including the `nonlogical` bookmark slug. Preserve the separate test identity and the Mac Jujutsu package pin.

## Verification

Compare the three profiles before and after the rename. Check suite selection, package outputs, command names and shell completions.

The x86_64-linux flake check and both Linux profile builds passed. All three environment suites evaluated independently. The Global Just tests passed in Bash, Fish and Zsh.

- Bazzite kept identical Home Manager file and package outputs. The activation script refers to the renamed VSIX and the new generation.
- The integration profile kept its activation derivation.
- The macOS profile evaluated with the same file targets and session variables. The command package name and its store path in Git aliases changed. No Darwin build or activation was performed.

After the bootstrap module was removed and the imports simplified, all three profiles evaluated to their previous activation derivations. The Linux builds, standalone suite evaluations and flake check passed.

All 20 extracted modules evaluated independently. The three profiles kept their activation derivations and both Linux builds produced identical store paths. The Linux flake check and Global Just shell tests passed.

After shell consolidation, all 11 remaining application and shared modules evaluated independently. The suite assertions, Linux flake check, Global Just tests and both Linux builds passed. Only the position of atuin-server-tools changed in the three package lists. The generated Linux home files differed only in store paths for man pages and fontconfig.

The btop move preserved all profile derivations. The SCM checks covered all 32 switch combinations and verified both optional tools’ generated author settings. The Linux flake check, suite evaluations and both Linux builds passed. The profiles kept the same package selection and Git and Jujutsu settings. Package ordering changed store paths. The generated Linux home files matched after normalizing those paths.

After moving the checkpoint helper into the shared module, all 32 switch combinations passed again. Only the helper changed position in the three package lists. Both Linux builds passed, and their generated home files and activation scripts matched after normalizing store paths.

The alias checks preserved 51 native aliases and resolved 56 shell aliases to documented functions. All four checkpoint commands passed in disposable repositories, including quoted notes, timestamps, subdirectories and empty trees. All 32 switch combinations, the suite evaluations, both Linux builds and the Linux flake check passed. The three profiles kept the same packages, file targets and session settings.

The Git-only default passed the standalone module and suite tests, all 32 explicit switch combinations and the Linux flake check. All three profiles evaluated with Git enabled and no checkpoint alias. Both Linux builds include Git, gh and StGit. Jujutsu, its gum and jq dependencies, and vcs-checkpoint-msg dropped out of the profiles.

Both README examples evaluated successfully. The renamed module and shell files preserved all three profile derivations and both Linux build outputs. The suite tests and Linux flake check passed.

Both host profiles evaluated with the shared author in Git and in optional Jujutsu, Mercurial and Sapling configurations. Jujutsu matched `nonlogical/*` on both hosts. The integration profile kept its test identity and build output. Both Linux builds and the Linux flake check passed.
