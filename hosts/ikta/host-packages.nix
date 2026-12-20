{
  pkgs,
  pkgsUnstable,
  ...
}: {
  environment.systemPackages = with pkgs; [
    audacity
    nodejs
    obs-studio
    zoom-us
    solidcraft
    bimcraft
    effectcraft
    kicad
    photocraft
    deckcraft
    ardour
    bruno
    gamemode
    godot
    osu-lazer
    torrential
    krita
    libreoffice
    inkscape
    prismlauncher
    alsa-scarlett-gui
    esptool
    t3code
    kdePackages.kdenlive
    (pkgsUnstable.makemkv.overrideAttrs (old: {
      # Session env (qt5ct/kvantum/HM qt module) injects Qt 5.15.18 plugin
      # paths from the stable channel; makemkv is built against unstable's
      # Qt 5.15.19 and aborts on the version mismatch. Unset the injected
      # vars before wrapQtAppsHook re-adds makemkv's own Qt paths.
      qtWrapperArgs =
        (old.qtWrapperArgs or [])
        ++ [
          "--unset QT_PLUGIN_PATH"
          "--unset QML2_IMPORT_PATH"
          "--unset QML_IMPORT_PATH"
          "--unset QT_QPA_PLATFORMTHEME"
          "--unset QT_STYLE_OVERRIDE"
        ];
    }))
  ];
}
