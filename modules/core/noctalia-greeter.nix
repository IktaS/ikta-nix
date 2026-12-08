{
  config,
  lib,
  username,
  host,
  ...
}: let
  vars = import ../../hosts/${host}/variables.nix;
  autoLogin = vars.autoLogin or true;
  keyboardLayout = vars.keyboardLayout or "us";
  keyboardVariant = vars.keyboardVariant or "";
in {
  config = {
    services.displayManager = {
      # Noctalia Greeter is a greetd front-end; greetd itself is enabled by the
      # noctalia-greeter NixOS module.
      noctalia-greeter = {
        enable = true;
        settings = {
          session.default = "hyprland";
          user.default = username;
          keyboard =
            {layout = keyboardLayout;}
            // lib.optionalAttrs (keyboardVariant != "") {variant = keyboardVariant;};
        };
      };

      defaultSession = "hyprland";

      # Kept for consistency with the other display-manager modules. greetd
      # itself uses `initial_session` below for automatic login.
      autoLogin = {
        enable = autoLogin;
        user = username;
      };
    };

    # Auto-login straight into Hyprland when the host asks for it. Without
    # this, greetd starts the Noctalia Greeter normally.
    services.greetd.settings = lib.mkIf autoLogin {
      initial_session = {
        command = "${lib.getExe' config.programs.hyprland.package "start-hyprland"}";
        user = username;
      };
    };
  };
}
