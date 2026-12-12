{
  host,
  config,
  pkgs,
  lib,
  ...
}: let
  vars = import ../../../hosts/${host}/variables.nix;
  extraMonitorSettings = vars.extraMonitorSettings or "";
  extraGestures = vars.touchpadGestures or [];
  keyboardLayout = vars.keyboardLayout or "us";
  keyboardVariant = vars.keyboardVariant or "";
  stylixImage = vars.stylixImage or null;

  hlib = import ./lib.nix {inherit lib pkgs;};

  # Treat only known US-based variants as implying layout = "us".
  usVariants = ["dvorak" "colemak" "workman" "intl" "us-intl" "altgr-intl"];
  normalizeUSVariant = v:
    if v == "us-intl"
    then "intl"
    else v;

  # If layout itself is a US variant (e.g., "dvorak", "us-intl"), normalize it
  layoutFromLayout =
    if builtins.elem keyboardLayout usVariants
    then "us"
    else keyboardLayout;
  variantFromLayout =
    if builtins.elem keyboardLayout usVariants
    then normalizeUSVariant keyboardLayout
    else "";

  # If the provided variant is a US variant, force layout to us; otherwise keep layout
  layoutFromVariant =
    if builtins.elem keyboardVariant usVariants
    then "us"
    else layoutFromLayout;
  variantFinal =
    if builtins.elem keyboardVariant usVariants
    then normalizeUSVariant keyboardVariant
    else if variantFromLayout != ""
    then variantFromLayout
    else keyboardVariant;

  hyprKbLayout = layoutFromVariant;
  hyprKbVariant = variantFinal;

  hostLines = lib.filter (l: l != "" && !(lib.hasPrefix "#" l)) (
    lib.map lib.trim (lib.splitString "\n" extraMonitorSettings)
  );
  monitorLines = lib.filter (lib.hasPrefix "monitor=") hostLines;
  workspaceLines = lib.filter (lib.hasPrefix "workspace=") hostLines;

  monitors =
    [
      (hlib.mkMonitor "monitor=,preferred,auto,auto")
      (hlib.mkMonitor "monitor=Virtual-1,1920x1080@60,auto,1")
    ]
    ++ lib.map hlib.mkMonitor monitorLines;
  workspaces = lib.map hlib.mkWorkspace workspaceLines;
in {
  home.packages = with pkgs; [
    grim
    slurp
    wl-clipboard
    swappy
    ydotool
    hyprpolkitagent
    hyprshot
    hyprshutdown
    hyprpicker
    #hyprland-qtutils # needed for banners and ANR messages
  ];
  systemd.user.targets.hyprland-session.Unit.Wants = [
    "xdg-desktop-autostart.target"
  ];
  # Place Files Inside Home Directory
  home.file = {
    "Pictures/Wallpapers" = {
      source = ../../../wallpapers;
      recursive = true;
    };
    ".face.icon".source = ./face.jpg;
    ".config/face.jpg".source = ./face.jpg;
  };
  wayland.windowManager.hyprland = {
    enable = true;
    configType = "lua";
    package = pkgs.hyprland;
    systemd = {
      enable = true;
      enableXdgAutostart = true;
      variables = ["--all"];
    };
    xwayland = {
      enable = true;
    };
    settings = {
      config = {
        input =
          {
            kb_layout = hyprKbLayout;
            kb_options = "caps:super";
            numlock_by_default = true;
            repeat_delay = 300;
            follow_mouse = 1;
            float_switch_override_focus = 0;
            sensitivity = 0;
            touchpad = {
              natural_scroll = false;
              disable_while_typing = true;
              scroll_factor = 0.8;
              tap_to_click = true;
              tap_and_drag = true;
              drag_lock = 2;
              clickfinger_behavior = false;
              middle_button_emulation = true;
            };
          }
          // lib.optionalAttrs (hyprKbVariant != "") {kb_variant = hyprKbVariant;};

        gestures = {
          workspace_swipe_distance = 400;
          workspace_swipe_invert = false;
          workspace_swipe_min_speed_to_force = 30;
          workspace_swipe_cancel_ratio = 0.4;
          workspace_swipe_create_new = false;
          workspace_swipe_forever = false;
        };

        scrolling = {
          column_width = 0.80;
          fullscreen_on_one_column = true;
          direction = "right";
          follow_focus = true;
        };

        general = {
          layout = "dwindle";
          gaps_in = 6;
          gaps_out = 8;
          border_size = 2;
          resize_on_border = true;
          col = {
            active_border = {
              colors = [
                "rgb(${config.lib.stylix.colors.base08})"
                "rgb(${config.lib.stylix.colors.base0C})"
              ];
              angle = 45;
            };
            inactive_border = "rgb(${config.lib.stylix.colors.base01})";
          };
        };

        # Moved out of `misc` in Hyprland 0.57.
        layers = {
          layers_hog_keyboard_focus = true;
        };

        misc = {
          initial_workspace_tracking = 0;
          mouse_move_enables_dpms = true;
          key_press_enables_dpms = true;
          disable_hyprland_logo = true;
          disable_splash_rendering = true;
          enable_swallow = false;
          vrr = 2;
          enable_anr_dialog = true;
          anr_missed_pings = 15;
        };

        dwindle = {
          preserve_split = true;
          smart_resizing = true;
          use_active_for_splits = true;
          smart_split = false;
          default_split_ratio = 1.0;
          split_bias = 0;
          precise_mouse_move = false;
        };

        decoration = {
          rounding = 10;
          blur = {
            enabled = true;
            size = 5;
            passes = 3;
            ignore_opacity = false;
            new_optimizations = true;
          };
          shadow = {
            enabled = true;
            range = 4;
            render_power = 3;
            color = "rgba(1a1a1aee)";
          };
        };

        ecosystem = {
          no_donation_nag = true;
          no_update_news = false;
        };

        cursor = {
          sync_gsettings_theme = true;
          no_hardware_cursors = 2;
          enable_hyprcursor = false;
          warp_on_change_workspace = 2;
          no_warps = true;
        };

        render = {
          direct_scanout = 0;
        };

        master = {
          new_status = "slave";
          new_on_top = false;
          new_on_active = "none";
          orientation = "left";
          mfact = 0.55;
          slave_count_for_center_master = 2;
          center_master_fallback = "left";
          smart_resizing = true;
          drop_at_cursor = true;
          always_keep_position = false;
        };

        # Ensure Xwayland windows render at integer scale; compositor scales them
        xwayland = {
          force_zero_scaling = true;
        };

        animations = {
          enabled = true;
        };
      };

      # 3-finger horizontal workspace swipe is always enabled; hosts can add
      # their own via `touchpadGestures` in variables.nix.
      # https://wiki.hypr.land/configuring/core/binds/gestures/
      gesture =
        [
          {
            fingers = 3;
            direction = "horizontal";
            action = "workspace";
            # Drag gain: above 1 makes the workspace follow the finger faster,
            # so less swipe distance is needed to switch.
            scale = 2.0;
          }
        ]
        ++ extraGestures;

      monitor = monitors;
      workspace_rule = workspaces;
    };
  };
}
