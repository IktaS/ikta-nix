{inputs, ...}: {
  nixpkgs.overlays = [
    # Provide pkgs.google-antigravity via antigravity-nix overlay
    inputs.antigravity-nix.overlays.default
    # Provide the fenix Rust toolchain as pkgs.fenix
    inputs.fenix.overlays.default
    # Discord's file picker and screenshare picker are broken under native
    # Wayland (Electron GTK3 dialogs and X11 desktopCapturer). Neutralize
    # NIXOS_OZONE_WL / ELECTRON_OZONE_PLATFORM_HINT in its launcher wrapper so
    # Discord always runs under XWayland.
    (let
      discordX11 = pkg:
        pkg.overrideAttrs (old: {
          postInstall =
            (old.postInstall or "")
            + ''
              for link in $out/bin/*; do
                target=$(readlink -f "$link")
                if head -c2 "$target" | grep -q '#!' && ! grep -q 'unset NIXOS_OZONE_WL' "$target"; then
                  sed -i '1a unset NIXOS_OZONE_WL ELECTRON_OZONE_PLATFORM_HINT' "$target"
                fi
              done
            '';
        });
    in
      _final: prev: {
        discord = discordX11 prev.discord;
        discord-canary = discordX11 prev.discord-canary;
      })
    # Build tumbler without EPUB thumbnailer (libgepub) to avoid webkitgtk
    (_final: prev: {
      xfce =
        prev.xfce
        // {
          tumbler = prev.xfce.tumbler.overrideAttrs (old: {
            buildInputs = prev.lib.remove prev.libgepub old.buildInputs;
          });
        };
      inkscape = prev.inkscape.overrideAttrs (old: {
        env =
          (old.env or {})
          // {
            NIX_CFLAGS_COMPILE = "-O2 -Wno-error=deprecated-declarations";
          };
      });
    })
  ];
}
