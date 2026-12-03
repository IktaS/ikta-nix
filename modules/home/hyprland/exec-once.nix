{
  host,
  lib,
  pkgs,
  ...
}: let
  vars = import ../../../hosts/${host}/variables.nix;
  inherit (vars) barChoice;
  additionalExecOnceSettings = vars.additionalExecOnceSettings or [];
  hlib = import ./lib.nix {inherit lib pkgs;};

  # Noctalia-specific startup commands (noctalia v5, managed by home module)
  noctaliaExec =
    if barChoice == "noctalia"
    then [
      "noctalia"
    ]
    else [];
  # Waybar-specific startup commands
  waybarExec =
    if barChoice != "noctalia"
    then [
      "killall -q awww;sleep .5 && awww-daemon"
      "killall -q waybar;sleep .5 && waybar"
      "killall -q swaync;sleep .5 && swaync"
      "nm-applet --indicator"
      "sh -lc 'sleep 2 && (qs-wallpapers-restore || waypaper --wallpaper ${vars.stylixImage} --backend awww) >/dev/null 2>&1 || true'"
    ]
    else [];

  commands =
    [
      "wl-paste --type text --watch cliphist store"
      "wl-paste --type image --watch cliphist store"
      "dbus-update-activation-environment --all --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
      "systemctl --user import-environment WAYLAND_DISPLAY XDG_CURRENT_DESKTOP"
      "systemctl --user start hyprpolkitagent"
      "qs -c overview"
      "hyprland-change-layout init"
    ]
    ++ noctaliaExec
    ++ waybarExec
    ++ additionalExecOnceSettings;

  luaCommands =
    map (
      entry: let
        e = hlib.mkExec entry;
        rule = lib.optionalString (e.rule != null) ", ${hlib.toLua e.rule}";
      in "  hl.exec_cmd(${hlib.toLua e.cmd}${rule})"
    )
    commands;
in {
  wayland.windowManager.hyprland.extraConfig = ''
    hl.on("hyprland.start", function()
    ${lib.concatStringsSep "\n" luaCommands}
    end)
  '';
}
