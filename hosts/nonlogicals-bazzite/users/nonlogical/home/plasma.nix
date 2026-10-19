{ lib, ... }:

{
  # Automatic login starts the session so desktop applications can run.
  # Use KDE's native startup lock rather than a later autostart command.
  xdg.configFile."kscreenlockerrc".text = lib.generators.toINI { } {
    Daemon = {
      LockOnStart = true;
      RequirePassword = true;
    };
  };
}
