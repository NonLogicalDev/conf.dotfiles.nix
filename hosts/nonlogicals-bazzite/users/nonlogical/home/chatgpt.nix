{ config, ... }:

let
  app = "${config.home.homeDirectory}/AppImages/ChatGPT.AppImage";
in
{
  # The manual updater builds this AppImage from OpenAI's signed RPM.
  home.file.".local/bin/update-chatgpt-appimage" = {
    executable = true;
    text = ''
      #!/usr/bin/env bash
      export APPIMAGETOOL="${config.home.homeDirectory}/.local/libexec/chatgpt-appimage/appimagetool"
      exec /usr/bin/bash /var/home/nonlogical/AgentHome/attachments/scripts/update-chatgpt-appimage.sh "$@"
    '';
  };

  xdg.dataFile."applications/chatgpt.desktop".text = ''
    [Desktop Entry]
    Name=ChatGPT
    Comment=ChatGPT by OpenAI
    GenericName=AI assistant
    Exec=${app} %U
    TryExec=${app}
    Icon=chatgpt
    Type=Application
    StartupNotify=true
    Categories=Utility;Development;
    MimeType=x-scheme-handler/codex;x-scheme-handler/http;x-scheme-handler/https;text/csv;application/vnd.openxmlformats-officedocument.wordprocessingml.document;application/vnd.openxmlformats-officedocument.presentationml.presentation;text/tab-separated-values;application/vnd.ms-excel;application/vnd.ms-excel.sheet.macroEnabled.12;application/vnd.openxmlformats-officedocument.spreadsheetml.sheet;
  '';

  xdg.configFile."autostart/chatgpt.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=ChatGPT
    Comment=Start ChatGPT with the Plasma session.
    TryExec=${app}
    Exec=${app}
    Icon=chatgpt
    Terminal=false
    StartupNotify=true
  '';
}
