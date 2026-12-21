# nl-mod-scm

The [base suite](../nl-suite-env-base.nix) imports [this module](default.nix). **Only Git is enabled by default.** If your profile already uses the base suite, set the identity in that profile and skip the import below.

```nix
{ inputs, ... }:

{
  imports = [ inputs.self.homeModules.nl-mod-scm ];

  nl-mod-scm.identity = {
    name = "Test User";
    email = "testuser@example.test";
  };
}
```

The Bazzite and MacBook Pro profiles both select `inputs.self.lib.nl-scm.identities.nonlogical`. Edit the [shared identity](../../../lib/nl-scm/identities.nix) to change the author or bookmark slug on both machines. The integration profile uses its own test identity.

## Choose tools

Each switch is independent. For example, to use Jujutsu without the Git configuration, set `nl-mod-scm.vcs-git.enable = false;` and `nl-mod-scm.vcs-jujutsu.enable = true;` in your profile. Also set `nl-mod-scm.identity.slug` for personal bookmark names. The slug accepts letters, digits, dots, underscores and hyphens.

| Switch under `nl-mod-scm` | Default | Effect |
| --- | --- | --- |
| [`vcs-git.enable`](vcs-git/default.nix) | On | Configures Git, installs `gh` and StGit, and keeps the global config [editable](../nl-mod-unmanaged/README.md). |
| [`vcs-jujutsu.enable`](vcs-jujutsu/default.nix) | Off | Configures `jj`, bookmark rules, aliases and log templates. |
| [`vcs-mercurial.enable`](vcs-mercurial/default.nix) | Off | Configures `hg` with the shared name and email. |
| [`vcs-sapling.enable`](vcs-sapling/default.nix) | Off | Configures `sl` with the shared name and email. |
| [`vcs-checkpoint-msg.enable`](default.nix) | Off | Installs [`vcs-checkpoint-msg`](../../../packages/vcs-checkpoint-msg/) and adds `checkpoint` to each enabled tool. |

## Save a local checkpoint

Enable `nl-mod-scm.vcs-checkpoint-msg.enable` to use `git checkpoint`, `jj checkpoint`, `hg checkpoint` or `sl checkpoint`. Each command saves the **whole working tree**. A note changes the commit message only.

```sh
git checkpoint "before refactoring"
```

This produces `checkpoint:manual - before refactoring`. Omit the note for a timestamp or pass `--role agent` to change the role.

- Git rebuilds the index from the working tree, so partially staged files are committed in full.
- Jujutsu commits the current change and starts a new working copy.
- Mercurial and Sapling use `commit --addremove` to include new and deleted files.

## Maintain aliases

Keep native aliases and short names in `cfg-*.nix`. For shell aliases, map the short name to a descriptive command. For example, [`sqp`](vcs-jujutsu/cfg-aliases.nix) calls `jj-aliases.sh squash_into_parent`. The script’s `main()` runs `cmd_squash_into_parent`.

The [Git](vcs-git/lib/aliases/git-aliases.sh), [StGit](vcs-git/lib/aliases/stg-aliases.sh) and [Jujutsu](vcs-jujutsu/lib/aliases/jj-aliases.sh) scripts can also be sourced. Each VCS keeps its checkpoint command in a separate `lib/aliases/checkpoint.bash`.

To add another VCS, define its switch and configuration in `vcs-<name>/default.nix`, import the directory in [default.nix](default.nix) and extend the [suite tests](../../../integration/test-suite/environment-suites.nix).
