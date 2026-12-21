# nl-mod-unmanaged

Keep your shell startup files and global Git config editable while Home Manager supplies shared settings. The [module](default.nix) exposes four independent switches under `programs.nl-unmanaged`. All four default to off.

The [shell module](../nl-mod-shell/default.nix) already enables Bash, Fish and Zsh. The [source control module](../nl-mod-scm/README.md) enables the Git integration when Git is on.

## Enable one integration

This Home Manager module adds Bash support without importing the whole shell environment. The generated hook includes the alias, so you can still edit `~/.bashrc` directly.

```nix
{ inputs, ... }:

{
  imports = [ inputs.self.homeModules.nl-mod-unmanaged ];

  programs.nl-unmanaged.bash.enable = true;
  programs.bash.shellAliases.ll = "ls -al";
}
```

## Where settings go

| Switch under `programs.nl-unmanaged` | Editable files | Generated settings |
| --- | --- | --- |
| [`bash.enable`](sh-bash.nix) | `~/.bashrc`, `~/.bash_profile`, `~/.profile`, `~/.bash_logout` | `~/.config/bash/rc/<name>.d/50-nix-managed.bash` |
| [`fish.enable`](sh-fish.nix) | `~/.config/fish/config.fish` | `~/.config/fish/conf.d/50-nix-managed.fish` |
| [`git.enable`](git.nix) | `~/.config/git/config` by default | `~/.config/git/config.d/50-nix-managed.conf` |
| [`zsh.enable`](sh-zsh.nix) | `~/.zshenv`, `~/.zprofile`, `~/.zshrc`, `~/.zlogin`, `~/.zlogout` | `~/.config/zsh/rc/<name>.d/50-nix-managed.zsh` |

For Bash and Zsh, `<name>` is the filename without its leading dot. A marked block loads the script that sources numbered hooks. For example, create `~/.config/zsh/rc/zshrc.d/90-local.zsh` to run local commands after the generated `50-nix-managed.zsh` hook.

Fish loads its own `conf.d` files. Git reads an include near the start of the editable config, so later entries can override single-valued settings. Git also reads `~/.gitconfig`. Including the same fragment in both files can duplicate multi-valued settings such as credential helpers.

## What activation changes

Keep personal edits outside the marked blocks. [The activation helper](../../../lib/nl-home/managed-block.nix) updates those blocks and preserves surrounding text. It stops if markers are duplicated or unbalanced.

Activation can replace a symlink that points into the Nix store with a regular file. Bash, Zsh and Git copy the existing file first. Fish puts its generated settings in `conf.d` and replaces a store link at `config.fish` with an empty file. The integrations refuse to replace links pointing elsewhere.

Build the profile to inspect its outputs before switching. These activation steps can write files even when Home Manager runs with `DRY_RUN`.
