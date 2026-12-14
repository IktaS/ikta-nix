{
  host,
  lib,
  config,
  pkgs,
  ...
}: let
  inherit (import ../../hosts/${host}/variables.nix) jackettEnable;
in {
  # Jackett runs the trackers torrential lacks, such as private ones, and serves
  # them as one Torznab feed that torrential searches through. Add trackers in the
  # web UI at http://jackett.local, then give torrential the API key from that UI:
  #   torrential indexers add http://127.0.0.1:9117 --key <api key>
  config = lib.mkIf jackettEnable {
    networking.hosts."127.0.0.1" = ["jackett.local"];

    services.jackett = {
      enable = true;
      port = 9117;
      openFirewall = false;
    };

    # Jackett has no listen-address option and on Linux binds every interface by
    # default. The firewall trusts tailscale0 and the web UI has no login, so keep
    # it on loopback with the flag its CLI provides.
    systemd.services.jackett.serviceConfig.ExecStart = lib.mkForce "${config.services.jackett.package}/bin/Jackett --NoUpdates --Port ${toString config.services.jackett.port} --DataFolder '${config.services.jackett.dataDir}' --ListenPrivate";

    # FlareSolverr solves Cloudflare and similar challenges for the indexers that
    # need it; Jackett is its only consumer here.
    services.flaresolverr = {
      enable = true;
      port = 8191;
      openFirewall = false;
    };

    # FlareSolverr's waitress server binds every interface by default and the
    # module exposes no host option. It has no login and drives a browser, so keep
    # it on loopback too.
    systemd.services.flaresolverr.environment.HOST = "127.0.0.1";

    # Jackett configures FlareSolverr only through ServerConfig.json, which its UI
    # writes; there is no flag or environment variable for it. Seed that file
    # before Jackett starts, also on first boot, so the setting survives rebuilds.
    # A partial file is fine: Jackett fills in its own defaults and API key.
    systemd.services.jackett.preStart = ''
      ${pkgs.python3}/bin/python3 - ${lib.escapeShellArg "${config.services.jackett.dataDir}/ServerConfig.json"} <<'PY'
      import json
      import os
      import sys

      path = sys.argv[1]
      config = {}
      if os.path.exists(path):
          with open(path) as file:
              config = json.load(file)

      if config.get("FlareSolverrUrl") != "http://127.0.0.1:8191":
          config["FlareSolverrUrl"] = "http://127.0.0.1:8191"
          temporary = path + ".tmp"
          with open(temporary, "w") as file:
              json.dump(config, file, indent=2)
          os.replace(temporary, path)
      PY
    '';

    # Port-free access to that UI, matching torrential.local. Jackett does not
    # check the Host header, so the name is convenience rather than a requirement.
    services.nginx = {
      enable = true;

      virtualHosts."jackett.local" = {
        listen = [
          {
            addr = "127.0.0.1";
            port = 80;
          }
        ];

        locations."/" = {
          proxyPass = "http://127.0.0.1:9117";
          # The UI's log and status updates arrive over SignalR.
          proxyWebsockets = true;
        };
      };
    };
  };
}
