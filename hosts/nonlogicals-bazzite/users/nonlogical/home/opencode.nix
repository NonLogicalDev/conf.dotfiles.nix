{ config, pkgs, ... }:

let
  # Advertise the LAN name without changing the shared server's bind address.
  cli = pkgs.writeShellApplication {
    name = "opencode";
    runtimeInputs = [ pkgs.qrencode ];
    text = ''
      readonly real_opencode=${pkgs.lib.escapeShellArg "${config.home.homeDirectory}/.opencode/bin/opencode"}
      if [[ "''${1-}" != pair ]]; then
        exec "$real_opencode" "$@"
      fi

      shift
      pair_arguments=("$@")
      explicit_address=false
      for argument in "$@"; do
        case "$argument" in
          --help|-h) exec "$real_opencode" pair "$@" ;;
          --url|--url=*|--remote|--remote=*) explicit_address=true ;;
        esac
      done
      if [[ "$explicit_address" == false ]]; then
        pair_arguments=(--url http://bazzite.test:49374 "''${pair_arguments[@]}")
      fi

      if pair_output="$("$real_opencode" pair "''${pair_arguments[@]}")"; then
        pairing_url=""
        readonly url_pattern='https?://[^[:space:]]+/auth/connect/[^[:space:]]+'
        while IFS= read -r line; do
          if [[ "$line" =~ $url_pattern ]]; then
            pairing_url="''${BASH_REMATCH[0]}"
            break
          fi
        done <<< "$pair_output"
      else
        status=$?
        printf '%s\n' "$pair_output"
        exit "$status"
      fi

      if [[ -z "$pairing_url" ]]; then
        printf '%s\n' "$pair_output"
        echo "OpenCode did not return a browser sign-in link." >&2
        exit 1
      fi

      # Native QR data requires the OpenCode app. A full-link QR works with a
      # phone camera and uses the same short-lived code as the printed link.
      printf '\n  Open this link in a browser, or scan the QR code with your camera:\n\n  %s\n\n' "$pairing_url"
      printf '%s' "$pairing_url" | qrencode -t UTF8 -m 2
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
