{...}: {
  # jackett.local is an nginx vhost on loopback; see modules/core/jackett.nix.
  xdg.desktopEntries.jackett = {
    name = "Jackett";
    genericName = "Torrent indexer proxy";
    comment = "Manage the trackers torrential searches through Torznab";
    exec = "xdg-open http://jackett.local";
    icon = "applications-internet";
    terminal = false;
    categories = ["Network" "FileTransfer"];
    settings.Keywords = "jackett;torznab;indexer;tracker;torrent;";
  };
}
