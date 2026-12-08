{
  pkgs,
  inputs,
  host,
  lib,
  ...
}: let
  vars = import ../../hosts/${host}/variables.nix;
  system = pkgs.stdenv.hostPlatform.system;
in {
  xdg = {
    enable = true;
    mime.enable = true;
    mimeApps = {
      enable = true;
      # If the host defines mimeDefaultApps in hosts/${host}/variables.nix,
      # use it to set per-host default applications.
      defaultApplications = lib.mkIf (vars ? mimeDefaultApps) vars.mimeDefaultApps;
    };
    portal = {
      enable = true;
      extraPortals = [
        pkgs.xdg-desktop-portal-gtk
        pkgs.xdg-desktop-portal-hyprland
        inputs.luciole.packages.${system}.default
      ];
      configPackages = [pkgs.hyprland];
      # Hyprland handles the compositor interfaces; Luciole provides the
      # Open/Save dialogs, with GTK as a fallback.
      config.hyprland = {
        default = ["hyprland" "gtk"];
        "org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
      };
    };
  };
}
