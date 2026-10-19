{ ... }:

{
  # Bazzite owns the native application; Home Manager owns session startup.
  xdg.configFile."autostart/chatgpt.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=ChatGPT
    Comment=Start ChatGPT with the Plasma session.
    TryExec=/usr/bin/chatgpt
    Exec=/usr/bin/chatgpt
    Icon=chatgpt
    Terminal=false
    StartupNotify=true
  '';
}
