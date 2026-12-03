{
  pkgs,
  inputs,
  ...
}: let
  # Use the unwrapped build so policies can be applied before wrapping.
  # (The modern nixpkgs firefox wrapper rejects a `policies` argument;
  # policies are now consumed by the unwrapped derivation itself.)
  base =
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta-unwrapped;

  # Settings currently configured through Zen's UI. They are applied as
  # defaults (Status = "default"), so an explicit user value still wins.
  zenPreferences = {
    "accessibility.typeaheadfind.flashBar" = 0;
    "browser.shell.checkDefaultBrowser" = false;
    "browser.uiCustomization.state" = ''{"placements":{"widget-overflow-fixed-list":[],"unified-extensions-area":["_6b733b82-9261-47ee-a595-2dda294a4d08_-browser-action"],"nav-bar":["back-button","forward-button","stop-reload-button","developer-button","customizableui-special-spring1","vertical-spacer","urlbar-container","customizableui-special-spring2","adnauseam_rednoise_org-browser-action","unified-extensions-button","reset-pbm-toolbar-button","_732216ec-0dab-43bb-ac85-4b5e1977599d_-browser-action"],"toolbar-menubar":["menubar-items"],"TabsToolbar":["tabbrowser-tabs","customizableui-special-spring3","zen-media-controls-toolbar","smartwindow-group-tabs-button","ai-window-toggle"],"vertical-tabs":[],"PersonalToolbar":["import-button","personal-bookmarks"],"zen-sidebar-top-buttons":["zen-toggle-compact-mode"],"zen-sidebar-foot-buttons":["zen-library-button","zen-workspaces-button","zen-create-new-button"]},"seen":["developer-button","screenshot-button","smartwindow-group-tabs-button","ai-window-toggle","adnauseam_rednoise_org-browser-action","_732216ec-0dab-43bb-ac85-4b5e1977599d_-browser-action","_6b733b82-9261-47ee-a595-2dda294a4d08_-browser-action"],"dirtyAreaCache":["nav-bar","vertical-tabs","zen-sidebar-foot-buttons","PersonalToolbar","toolbar-menubar","TabsToolbar","zen-sidebar-top-buttons","unified-extensions-area"],"currentVersion":28,"newElementCount":5}'';
    "sidebar.visibility" = "hide-on-close";
    "zen.view.use-single-toolbar" = false;
    "zen.workspaces.continue-where-left-off" = true;
  };

  mkPreference = value: {
    Value = value;
    Status = "default";
    Type =
      if builtins.isBool value
      then "boolean"
      else if builtins.isInt value
      then "number"
      else "string";
  };

  # Firefox/Zen enterprise policies. ExtensionSettings installs add-ons on
  # startup; Preferences stores the browser-configured settings as defaults.
  policies = {
    Preferences = builtins.mapAttrs (_: mkPreference) zenPreferences;
    ExtensionSettings = {
      # Yomitan (popup dictionary)
      "{6b733b82-9261-47ee-a595-2dda294a4d08}" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/yomitan/latest.xpi";
      };
      # Surfshark VPN
      "{732216ec-0dab-43bb-ac85-4b5e1977599d}" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/surfshark-vpn-proxy/latest.xpi";
      };
      # AdNauseam (ad/tracker obfuscation)
      "adnauseam@rednoise.org" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/adnauseam/latest.xpi";
      };
      # BetterTTV (Twitch emotes)
      "firefox@betterttv.net" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/betterttv/latest.xpi";
      };
    };
  };

  zenPkg = pkgs.wrapFirefox (base.override {inherit policies;}) {
    icon = "zen-browser";
  };
in {
  # Install Zen Browser for the user, with default extensions and preferences
  home.packages = [zenPkg];
}
