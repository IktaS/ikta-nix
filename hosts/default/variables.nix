{
  # Git Configuration ( For Pulling Software Repos )
  gitUsername = "IktaS";
  gitEmail = "imamrafiia@gmail.com";

  # Set Display Manager
  # `tui` for Text login
  # `sddm` for graphical GUI (default)
  displayManager = "tui";

  # Enable/disable bundled applications
  tmuxEnable = false;
  alacrittyEnable = false;
  weztermEnable = true;
  ghosttyEnable = false;
  vscodeEnable = false;
  antigravityEnable = false; # Google port of vscodium
  helixEnable = false;
  doomEmacsEnable = false;
  pythonEnable = false;

  # Hyprland Settings
  # You can configure multiple monitors.
  # Inside the quotes, create a new line for each monitor.
  extraMonitorSettings = "
    monitor=,preferred,auto,auto
    monitor=Virtual-1,1920x1080@60,auto,1
  ";

  # Extra commands run once at Hyprland startup
  additionalExecOnceSettings = [];

  # Bar/Shell Settings
  # Choose between noctalia or waybar
  barChoice = "noctalia";

  # Waybar Settings (used when barChoice = "waybar")
  waybarChoice = ../../modules/home/waybar/waybar-curved.nix;
  clock24h = false;

  # Program Options
  # Set Default Browser
  browser = "chromium";

  # Available Options:
  # Kitty, ghostty, wezterm, alacritty
  # Note: kitty, wezterm, alacritty have to be enabled above
  terminal = "wezterm"; # Set Default System Terminal

  keyboardLayout = "us";
  keyboardVariant = "";
  consoleKeyMap = "us";

  # For hybrid support (Intel/NVIDIA Prime or AMD/NVIDIA)
  intelID = "PCI:1:0:0";
  amdgpuID = "PCI:5:0:0";
  nvidiaID = "PCI:0:2:0";

  # Enable NFS
  enableNFS = true;

  # Enable Printing Support
  printEnable = true;

  # Enable Thunar GUI File Manager
  # Yazi is default File Manager
  thunarEnable = true;

  # Set Stylix Image
  # This will set your color palette
  # Add new images to ~/ikta-nix/wallpapers
  stylixImage = ../../wallpapers/4.jpg;

  # Set Animation style
  animChoice = ../../modules/home/hyprland/animations-def.nix;

  # RQuickShare settings
  rQuickSharePort = 12588;

  # Set network hostId if required (needed for zfs)
  # Otherwise leave as-is
  hostId = "5ab03f50";

  # Wake on LAN
  enableWoL = false;
  wolInterface = "enp9s0"; # Ethernet interface

  # Tailscale VPN mesh
  enableTailscale = false;

  # The torrential BitTorrent web app (http://torrential.local)
  torrentialEnable = false;

  # Jackett's Torznab indexer proxy for torrential (http://jackett.local)
  jackettEnable = false;

  # Sunshine game streaming server
  enableSunshine = false;
}
