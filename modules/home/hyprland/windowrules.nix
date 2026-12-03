_: let
  rule = name: match: effects: {inherit name match;} // effects;
in {
  wayland.windowManager.hyprland.settings = {
    window_rule = [
      (rule "modal-float" {modal = 1;} {float = true;})
      (rule "modal-center" {modal = 1;} {center = true;})

      (rule "Resolve" {
        class = ''^(\bresolve\b)$'';
        xwayland = 1;
      } {no_blur = true;})
      (rule "Thunar" {class = ''^([Tt]hunar|org.gnome.Nautilus|[Pp]cmanfm-qt)$'';} {tag = "+file-manager";})

      (rule "Terminals" {class = ''^(com.mitchellh.ghostty|org.wezfurlong.wezterm|Alacritty|kitty|kitty-dropterm|dropterminal)$'';} {tag = "+terminal";})
      (rule "Brave-browser" {class = ''^(Brave-browser(-beta|-dev|-unstable)?)$'';} {tag = "+browser";})
      (rule "Firefox" {class = ''^([Ff]irefox|org.mozilla.firefox|[Ff]irefox-esr)$'';} {tag = "+browser";})
      (rule "Google-chrome" {class = ''^([Gg]oogle-chrome(-beta|-dev|-unstable)?)$'';} {tag = "+browser";})
      (rule "Chromium-browser" {class = ''^([Cc]hromium(-browser|-beta|-dev|-unstable)?)$'';} {
        workspace = "2 silent";
        tag = "+browser";
      })
      (rule "Zen-browser" {class = ''^[Zz]en(-beta|-twilight)?$'';} {tag = "+browser";})
      (rule "Thorium-browser" {class = ''^([Tt]horium-browser|[Cc]achy-browser)$'';} {tag = "+browser";})
      (rule "vscodium" {class = ''^(codium|codium-url-handler|VSCodium)$'';} {tag = "+projects";})
      (rule "vscode" {class = ''^(VSCode|code-url-handler)$'';} {tag = "+projects";})
      (rule "Discord" {class = ''^([Dd]iscord|[Ww]ebCord|[Vv]esktop)$'';} {tag = "+im";})
      (rule "Ferdium" {class = ''^([Ff]erdium)$'';} {
        center = true;
        float = true;
        size = "60% 70%";
        tag = "+im";
      })
      (rule "Whatsapp" {class = ''^([Ww]hatsapp-for-linux)$'';} {tag = "+im";})
      (rule "Telegram-desktop" {class = ''^(org.telegram.desktop|io.github.tdesktop_x64.TDesktop)$'';} {tag = "+im";})
      (rule "teams-for-linux" {class = ''^(teams-for-linux)$'';} {tag = "+im";})
      (rule "gamescope" {class = ''^(gamescope)$'';} {tag = "+games";})
      (rule "steam-app" {class = ''^(steam_app\d+)$'';} {tag = "+games";})
      (rule "Steam" {class = ''^([Ss]team)$'';} {tag = "+gamestore";})
      (rule "Lutris" {title = ''^([Ll]utris)$'';} {tag = "+gamestore";})
      (rule "heroicgameslauncher" {class = ''^(com.heroicgameslauncher.hgl)$'';} {tag = "+gamestore";})
      (rule "gnome-disks" {class = ''^(gnome-disks|wihotspot(-gui)?)$'';} {tag = "+settings";})
      (rule "rofi" {class = ''^([Rr]ofi)$'';} {
        tag = "+settings";
        no_blur = false;
      })
      (rule "FileRoller" {class = ''^(file-roller|org.gnome.FileRoller)$'';} {tag = "+settings";})
      (rule "NetworkManger" {class = ''^(nm-applet|nm-connection-editor|blueman-manager)$'';} {tag = "+settings";})
      (rule "PlusAudio" {class = ''^(pavucontrol|org.pulseaudio.pavucontrol|com.saivert.pwvucontrol)$'';} {
        center = true;
        tag = "+settings";
        no_blur = false;
      })
      (rule "nwg-look" {class = ''^(nwg-look|qt5ct|qt6ct|[Yy]ad)$'';} {tag = "+settings";})
      (rule "xdg-desktop-portal-gtk" {class = "(xdg-desktop-portal-gtk)";} {tag = "+settings";})
      (rule "blueman" {class = "(.blueman-manager-wrapped)";} {tag = "+settings";})
      (rule "nwg-displays" {class = "(nwg-displays)";} {tag = "+settings";})
      (rule "Picture-in-Picture" {title = ''^(Picture-in-Picture)$'';} {
        float = true;
        move = "72% 7%";
        opacity = "0.95 0.75";
        pin = false;
        keep_aspect_ratio = true;
      })
      (rule "ThunarFileMgr" {
          class = "([Tt]hunar)";
          title = "negative:(.*[Tt]hunar.*)";
        } {
          center = true;
          float = true;
        })
      (rule "Authentication-Required" {title = ''^(Authentication Required)$'';} {
        center = true;
        float = true;
      })
      (rule "IdleInhibit-fullscreen-1" {class = ".*";} {idle_inhibit = "fullscreen";})
      (rule "IdleInhibit-fullscreen-2" {title = ".*";} {idle_inhibit = "fullscreen";})
      (rule "IdleInhibit-fullscreen-3" {fullscreen = 1;} {idle_inhibit = "fullscreen";})
      (rule "Settings-Tag" {tag = "settings*";} {
        float = true;
        opacity = "0.8 0.7";
        size = "70% 70%";
        no_blur = false;
      })
      (rule "WayPaper" {class = ''^([Ww]aypaper)$'';} {
        float = true;
        no_blur = false;
      })
      (rule "mpv-or-clapper" {class = ''^(mpv|com.github.rafostar.Clapper)$'';} {float = true;})
      (rule "codium-url-handler" {
        class = "(codium|codium-url-handler|VSCodium)";
        title = "negative:(.*codium.*|.*VSCodium.*)";
      } {float = true;})
      (rule "heroicgameslauncher-1" {
        class = ''^(com.heroicgameslauncher.hgl)$'';
        title = "negative:(Heroic Games Launcher)";
      } {float = true;})
      (rule "Steam-negative-title" {
        class = ''^([Ss]team)$'';
        title = "negative:^([Ss]team)$";
      } {float = true;})
      (rule "Add-Folder" {initial_title = "(Add Folder to Workspace)";} {
        float = true;
        size = "70% 60%";
      })
      (rule "Open-File" {initial_title = "(Open Files)";} {
        float = true;
        size = "70% 60%";
      })
      (rule "Wants-to-Save" {initial_title = "(wants to save)";} {float = true;})
      (rule "Browsers" {tag = "browser*";} {opacity = "1.0 1.0";})
      (rule "Projects" {tag = "projects*";} {opacity = "0.9 0.8";})
      (rule "Instant-Messaging" {tag = "im*";} {opacity = "0.94 0.86";})
      (rule "File-Managers" {tag = "file-manager*";} {opacity = "0.9 0.8";})
      (rule "Terminals-opacity" {tag = "terminal*";} {
        opacity = "0.8 0.7";
        no_blur = false;
      })
      (rule "windowrule-77" {class = ''^(gedit|org.gnome.TextEditor|mousepad)$'';} {opacity = "0.8 0.7";})
      (rule "windowrule-78" {class = ''^(seahorse)$'';} {opacity = "0.9 0.8";})
      (rule "windowrule-79" {tag = "games*";} {no_blur = true;})
      (rule "windowrule-80" {tag = "games*";} {fullscreen = true;})
      (rule "qs-keybinds" {title = ''^(Hyprland Keybinds|Emacs Leader Keybinds|Kitty Configuration|WezTerm Configuration|Ghostty Configuration|Yazi Configuration)$'';} {
        float = true;
        center = true;
        size = "55% 66%";
      })
      (rule "qs-cheatsheets" {title = ''^(Cheatsheets Viewer)$'';} {
        float = true;
        center = true;
        size = "65% 60%";
      })
      (rule "qs-extended-viewers" {title = ''^(Hyprland Keybinds|Niri Keybinds|BSPWM Keybinds|i3 Keybinds|Sway Keybinds|DWM Keybinds|Emacs Leader Keybinds|Kitty Configuration|WezTerm Configuration|Ghostty Configuration|Yazi Configuration|Cheatsheets Viewer|Documentation Viewer)$'';} {
        float = true;
        center = true;
        size = "55% 66%";
      })
      (rule "QS-Wallpapers" {
          class = ''^(org\.qt-project\.qml)$'';
          title = ''^(Wallpapers)$'';
        } {
          border_size = 0;
          float = true;
          no_blur = true;
          no_shadow = true;
          rounding = 12;
        })
      (rule "QA-Video-Wallpapers" {
          class = ''^(org\.qt-project\.qml)$'';
          title = ''^(Video Wallpapers)$'';
        } {
          border_size = 0;
          center = true;
          float = true;
          no_blur = true;
          no_shadow = true;
          rounding = 12;
        })
      (rule "QS-wlogout" {
          class = ''^(org\.qt-project\.qml)$'';
          title = ''^(qs-wlogout)$'';
        } {
          border_size = 0;
          center = true;
          float = true;
          opacity = "1.0 1.0";
          rounding = 20;
        })
      (rule "QA-Panels" {
          class = ''^(org\.qt-project\.qml)$'';
          title = ''^(Panels)$'';
        } {
          center = true;
          float = true;
          no_blur = true;
          no_shadow = true;
          rounding = 12;
        })
      (rule "QS-Cheatsheets" {
          class = ''^(org\.qt-project\.qml)$'';
          title = ''^(Cheatsheets Viewer)$'';
        } {
          border_size = 0;
          center = true;
          float = true;
          no_shadow = true;
          rounding = 12;
        })
      (rule "QS-Documentation-Viewer" {
          class = ''^(org\.qt-project\.qml)$'';
          title = ''^(Documentation Viewer)$'';
        } {
          border_size = 0;
          center = true;
          float = true;
          no_shadow = true;
          rounding = 12;
        })
    ];
  };
}
