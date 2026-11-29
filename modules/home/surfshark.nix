{pkgs, ...}: let
  # Surfshark is a Flatpak (not packaged in nixpkgs yet). Its `.desktop` entry
  # uses `--file-forwarding`, and after login the Flatpak session helper/portal
  # can still be starting up, which made the very first launch hang forever
  # (a `flatpak run` that never spawns a sandbox). This wrapper:
  #   1. waits for the Flatpak D-Bus session helper to be available,
  #   2. serializes launches so double-clicks can't spawn concurrent sandboxes,
  #   3. retries if the sandbox fails to come up.
  surfsharkLauncher = pkgs.writeShellScript "surfshark-launch" ''
    export PATH=/run/current-system/sw/bin:''${PATH:-}

    # One launch at a time. The lock is held for the app's whole lifetime, so a
    # second click while it's starting/running simply exits instead of racing.
    exec 9>"''${XDG_RUNTIME_DIR:-/tmp}/surfshark-launch.lock"
    flock -n 9 || exit 0

    # Flatpak's session helper is D-Bus activated at login; wait until it owns
    # its bus name before launching to avoid the startup race.
    for _ in $(seq 1 100); do
      if busctl --user call org.freedesktop.DBus /org/freedesktop/DBus \
           org.freedesktop.DBus NameHasOwner s org.freedesktop.Flatpak 2>/dev/null \
           | grep -q 'b true'; then
        break
      fi
      sleep 0.1
    done

    app_running() {
      pgrep -f '/app/opt/Surfshark/surfshark --enable' >/dev/null 2>&1
    }

    # Electron is single-instance; if it's already up there's nothing to do.
    app_running && exit 0

    for _attempt in 1 2 3; do
      flatpak run com.surfshark.Surfshark &
      pid=$!
      for _ in $(seq 1 150); do
        if app_running; then
          wait "$pid"
          exit 0
        fi
        kill -0 "$pid" 2>/dev/null || break
        sleep 0.2
      done
      # Sandbox never came up (or exited) — clean up and retry once more.
      kill "$pid" 2>/dev/null
      wait "$pid" 2>/dev/null
      sleep 1
    done
  '';
in {
  # Shadow the Flatpak-exported desktop entry (XDG_DATA_HOME wins over
  # /var/lib/flatpak/exports/share) so launchers such as Noctalia use the
  # resilient wrapper instead of the raw `flatpak run --file-forwarding` call.
  xdg.desktopEntries."com.surfshark.Surfshark" = {
    name = "Surfshark";
    genericName = "VPN client";
    comment = "Keep your online activity and personal information secure.";
    exec = "${surfsharkLauncher}";
    icon = "com.surfshark.Surfshark";
    categories = ["Utility"];
    terminal = false;
    mimeType = ["x-scheme-handler/surfshark"];
    settings.StartupWMClass = "Surfshark";
  };
}
