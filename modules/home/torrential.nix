{pkgs, ...}: let
  url = "http://torrential.local";
in {
  # torrential's own `engine install` writes a unit into ~/.config/systemd/user,
  # which a Nix-managed home would lose on the next switch (and `engine uninstall`
  # would delete). This declares the same unit instead: the engine then runs
  # without a terminal open, so downloads continue and the web app stays up.
  #
  # The command matches what upstream writes, `daemon run --service`, which tells
  # the engine systemd starts it again after a self-update restart.
  systemd.user.services.torrential = {
    Unit = {
      Description = "torrential engine";
    };

    Service = {
      ExecStart = "${pkgs.torrential}/bin/torrential daemon run --service";
      Restart = "on-failure";
      RestartSec = 5;
    };

    Install.WantedBy = ["default.target"];
  };

  # torrential.local is an nginx vhost on loopback; see hosts/ikta-laptop/default.nix.
  xdg.desktopEntries.torrential = {
    name = "Torrential";
    genericName = "BitTorrent client";
    comment = "Search for torrents and films, and watch them while they download";
    exec = "xdg-open ${url}";
    icon = "applications-internet";
    terminal = false;
    categories = ["Network" "AudioVideo" "Player" "FileTransfer"];
    settings.Keywords = "torrent;magnet;download;stream;film;";
  };
}
