{ config, pkgs, ... }:

let
  # Advertise the LAN name without changing the shared server's bind address.
  cli = pkgs.writeShellApplication {
    name = "opencode";
    text = ''
      real_opencode=${pkgs.lib.escapeShellArg "${config.home.homeDirectory}/.opencode/bin/opencode"}
      if [[ "''${1-}" == pair ]]; then
        for argument in "$@"; do
          case "$argument" in
            --url|--url=*|--remote|--remote=*|--help|-h)
              exec "$real_opencode" "$@"
              ;;
          esac
        done
        shift
        exec "$real_opencode" pair --url http://bazzite.test:49374 "$@"
      fi
      exec "$real_opencode" "$@"
    '';
  };
in
{
  # The installed updater owns the native binary. Nix owns this CLI entry point.
  home.file.".local/bin/opencode".source = "${cli}/bin/opencode";

  # Use the same built-in shared server as the native clients. Authentication
  # and provider settings remain in OpenCode's app-managed state.
  systemd.user.services.opencode = {
    Unit.Description = "OpenCode local network server";
    Service = {
      Type = "oneshot";
      RemainAfterExit = true;
      WorkingDirectory = "%h";
      Environment = "PATH=%h/.local/bin:%h/.opencode/bin:%h/.lmstudio/bin:%h/.nix-profile/bin:/usr/local/bin:/usr/bin:/bin";
      ExecStart = "%h/.opencode/bin/opencode service start";
      ExecStop = "%h/.opencode/bin/opencode service stop";
      TimeoutStartSec = 60;
      TimeoutStopSec = 30;
    };
    Install.WantedBy = [ "default.target" ];
  };
}
