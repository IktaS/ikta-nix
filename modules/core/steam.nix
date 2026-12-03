{
  lib,
  pkgs,
  config,
  ...
}: let
  cfg = config.gaming.steam;
in {
  options.gaming.steam.mangohud = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Enable MangoHud for games launched through Steam.";
    };
    config = lib.mkOption {
      type = lib.types.str;
      default = "read_cfg,no_display";
      description = "MangoHud configuration string passed to games (default keeps the HUD hidden and only reads the global config).";
    };
  };

  config = {
    programs = {
      steam = {
        enable = true;
        remotePlay.openFirewall = true;
        dedicatedServer.openFirewall = true;
        gamescopeSession.enable = true;
        extraCompatPackages = [pkgs.proton-ge-bin];
        extest.enable = true;
        package = pkgs.steam.override {
          extraEnv =
            {
              PROTON_LOCAL_SHADER_CACHE = "1";
              MESA_SHADER_CACHE_MAX_SIZE = "16G";
              MESA_GLSL_CACHE_MAX_SIZE = "16G";
            }
            // lib.optionalAttrs cfg.mangohud.enable {
              MANGOHUD = "1";
              MANGOHUD_CONFIG = cfg.mangohud.config;
            };
        };
      };

      gamescope = {
        enable = true;
        capSysNice = true;
        args = [
          "--rt"
          "--expose-wayland"
        ];
      };
    };
  };
}
