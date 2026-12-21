{
  config,
  inputs,
  lib,
  pkgs,
  ...
}:

let
  json = pkgs.formats.json { };
  exactContract = inputs.self.packages.${pkgs.stdenv.hostPlatform.system}.nl-editor-exact-contract-vsix;
in
{
  # Register just the pinned VSIX through the host RPM. Let VSCodium maintain
  # the mutable extension index alongside manually installed extensions.
  home.activation.installExactContract = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    if [[ -x /usr/bin/codium && ! -v DRY_RUN ]]; then
      if ! /usr/bin/codium --list-extensions --show-versions | grep -Fx 'exact.exact-contract@${exactContract.version}' >/dev/null; then
        run /usr/bin/codium --install-extension ${exactContract}/exact-contract.vsix
      fi
    fi
  '';

  xdg.configFile = {
    "VSCodium/User/settings.json".source = json.generate "vscodium-settings.json" {
      # KDE's Caps/Escape remap needs keyCode dispatch with the native editor.
      "keyboard.dispatch" = "keyCode";
      "files.trimTrailingWhitespace" = true;
      "files.autoSave" = "onFocusChange";
      "files.exclude" = {
        "**/.tmp" = true;
        "vendor" = true;
        "**/.git" = true;
        "**/.DS_Store" = true;
        "go-build/.go" = true;
        "**/*.test" = true;
        "Godeps/_workspace" = true;
        "**/coverage.html" = true;
        "**/_build" = true;
      };

      "editor.fontFamily" = "Monaco, Menlo, monospace";
      "editor.lineHeight" = 18;
      "editor.fontSize" = 14;
      "editor.fontLigatures" = false;
      "editor.formatOnType" = true;
      "editor.scrollBeyondLastLine" = false;
      "editor.cursorSmoothCaretAnimation" = "on";
      "editor.tabSize" = 4;
      "editor.cursorStyle" = "line";
      "editor.insertSpaces" = false;
      "editor.lineNumbers" = "on";
      "editor.wordSeparators" = "/\\()\"':,.;<>~!@#$%^&*|+=[]{}`?-";
      "editor.wordWrap" = "off";
      "editor.inlineSuggest.enabled" = true;

      "terminal.integrated.fontSize" = 14;
      "terminal.integrated.copyOnSelection" = true;
      "workbench.tree.indent" = 20;
      "workbench.tree.renderIndentGuides" = "always";
      "workbench.list.multiSelectModifier" = "alt";
      "workbench.iconTheme" = "vscode-icons";
      "workbench.colorTheme" = "Copilot Theme";
      "oneDarkPro.italic" = false;

      "vim.easymotion" = true;
      "vim.foldfix" = true;
      "vim.leader" = " ";
      "vim.visualstar" = true;
      "vim.enableNeovim" = true;
      "vim.highlightedyank.enable" = true;
      "vim.insertModeKeyBindings" = [
        {
          before = [ "up" ];
          after = [
            "<C-o>"
            "g"
            "k"
          ];
        }
        {
          before = [ "down" ];
          after = [
            "<C-o>"
            "g"
            "j"
          ];
        }
      ];
      "vim.normalModeKeyBindings" = [
        {
          before = [ "k" ];
          after = [
            "g"
            "k"
          ];
        }
        {
          before = [ "j" ];
          after = [
            "g"
            "j"
          ];
        }
      ];

      "gitlens.views.repositories.files.layout" = "tree";
      "diffEditor.ignoreTrimWhitespace" = true;
      "diffEditor.renderSideBySide" = true;
      "typescript.updateImportsOnFileMove.enabled" = "always";
      "javascript.updateImportsOnFileMove.enabled" = "always";
      "[go]"."editor.formatOnSave" = false;
      "go.gopath" = "\${env:HOME}/go";
      "go.toolsGopath" = "\${env:HOME}/go";
      "go.formatTool" = "gofmt";
      "gopls"."formatting.gofumpt" = false;
      "go.useLanguageServer" = true;
      "go.useCodeSnippetsOnFunctionSuggest" = true;
      "go.trace.server" = "verbose";
      "platformio-ide.disablePIOHomeStartup" = true;
      "workbench.editorAssociations"."*.ipynb" = "jupyter.notebook.ipynb";
      "yaml.customTags" = [
        "!encrypted/pkcs1-oaep scalar"
        "!vault scalar"
      ];
      "redhat.telemetry.enabled" = false;
      "[typescript]"."editor.defaultFormatter" = "esbenp.prettier-vscode";
      "[typescriptreact]"."editor.defaultFormatter" = "esbenp.prettier-vscode";
      "[javascript]"."editor.defaultFormatter" = "esbenp.prettier-vscode";
      "[cpp]"."editor.defaultFormatter" = "ms-vscode.cpptools";
      "calva.paredit.defaultKeyMap" = "strict";
      "security.workspace.trust.untrustedFiles" = "open";
      "notebook.lineNumbers" = "on";
      "notebook.output.textLineLimit" = 50;
      "cmake.pinnedCommands" = [
        "workbench.action.tasks.configureTaskRunner"
        "workbench.action.tasks.runTask"
      ];
      "github.copilot.enable" = {
        "*" = true;
        plaintext = false;
        markdown = true;
        scminput = false;
      };
    };

    "VSCodium/User/keybindings.json".source = json.generate "vscodium-keybindings.json" [
      {
        key = "ctrl+shift+v";
        command = "editor.action.clipboardPasteAction";
      }
      {
        key = "ctrl+v";
        command = "-editor.action.clipboardPasteAction";
      }
      {
        key = "ctrl+shift+v";
        command = "-markdown.showPreview";
        when = "!notebookEditorFocused && editorLangId == 'markdown'";
      }
      {
        key = "ctrl+shift+c";
        command = "-workbench.action.terminal.openNativeConsole";
        when = "!terminalFocus";
      }
      {
        key = "ctrl+shift+c";
        command = "editor.action.clipboardCopyAction";
      }
      {
        key = "ctrl+c";
        command = "-editor.action.clipboardCopyAction";
      }
    ];
  };

  # Existing Git/editor integrations invoke `code`; keep that entry point
  # attached to the host's VSCodium without installing another editor build.
  home.file.".local/bin/code".source = config.lib.file.mkOutOfStoreSymlink "/usr/bin/codium";
}
