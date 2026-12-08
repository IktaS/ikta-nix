{...}: {
  imports = [
    ./hardware.nix
    ./host-packages.nix
    ./mcsr.nix
  ];

  services.asusd.enable = true;

  # asusd.service has ReadOnlyPaths=/ and ReadWritePaths=/etc/asusd/, which
  # fails at step NAMESPACE if the dir doesn't exist (only created when a
  # config option like profileConfig/fanCurvesConfig is set).
  environment.etc."asusd/.keep".text = "";

  # iGPU/dGPU switching (Hybrid / Integrated / Ultimate modes)
  services.supergfxd.enable = true;

  # The torrential web app, reachable as http://torrential.local.
  #
  # The engine refuses any request over loopback whose Host or Origin is not a
  # loopback address — its defense against a page that rebinds a hostname to
  # 127.0.0.1 — so a plain /etc/hosts entry returns 403. This vhost is what makes
  # the name work: nginx listens on loopback only, matches the Host, and names
  # 127.0.0.1:47919 when it talks to the engine.
  networking.hosts."127.0.0.1" = ["torrential.local"];

  services.nginx = {
    enable = true;

    virtualHosts = {
      # The default vhost, replaced so that the stock welcome page is not served
      # and so that port 80 is bound on loopback only. Anything whose Host is not
      # torrential.local lands here and gets no response, which keeps a page that
      # rebinds a hostile name to 127.0.0.1 from reaching the proxy.
      localhost = {
        default = true;
        listen = [
          {
            addr = "127.0.0.1";
            port = 80;
          }
        ];
        locations."/".return = "444";
      };

      "torrential.local" = {
        listen = [
          {
            addr = "127.0.0.1";
            port = 80;
          }
        ];

        locations."/" = {
          proxyPass = "http://127.0.0.1:47919";

          # The engine checks both headers, and a browser reaching this vhost sends
          # torrential.local in each. They are rewritten to what the engine expects.
          # Playback streams large files, so leave buffering to the engine.
          extraConfig = ''
            proxy_set_header Host 127.0.0.1:47919;
            proxy_set_header Origin http://127.0.0.1:47919;
            proxy_buffering off;
            proxy_request_buffering off;
          '';
        };
      };
    };
  };
}
