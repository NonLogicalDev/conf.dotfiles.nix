{ ... }:

{
  # Gear Lever updates the AppImage at this stable path. Start the desktop UI
  # with the user's graphical session, after a reboot and desktop login.
  xdg.configFile."autostart/lmstudio.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=LM Studio
    Comment=Use the chat UI or local server to experiment and develop with local LLMs.
    Icon=ai.elementlabs.lmstudio
    TryExec=/home/nonlogical/AppImages/lmstudio.appimage
    Exec=env DESKTOPINTEGRATION=1 /home/nonlogical/AppImages/lmstudio.appimage %U
    Terminal=false
    MimeType=x-scheme-handler/lmstudio;
    Categories=Development;
    Keywords=developer;llm;
    StartupWMClass=ai.elementlabs.lmstudio
  '';
}
