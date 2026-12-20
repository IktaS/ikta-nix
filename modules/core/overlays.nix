{inputs, ...}: {
  nixpkgs.overlays = [
    # Provide pkgs.google-antigravity via antigravity-nix overlay
    inputs.antigravity-nix.overlays.default
    # Provide the fenix Rust toolchain as pkgs.fenix
    inputs.fenix.overlays.default

    # nixpkgs' fetchurl runs curl with `--continue-at -`, which curl rejects
    # ("curl: (43) HTTP upload cannot be resumed") for SEGGER's J-Link download
    # because it needs a POST to accept the license. Fetch the same tarball with
    # a plain curl run instead; the hash is unchanged.
    (_final: prev: let
      jlinkSrc =
        prev.runCommand "JLink_Linux_V970_x86_64.tgz" {
          outputHash = "sha256-oYDvdsSIw/rlM/foZRUuD/0TzvONOtQL5fr3XmJkowI=";
          outputHashMode = "flat";
          nativeBuildInputs = [prev.curl];
          SSL_CERT_FILE = "${prev.cacert}/etc/ssl/certs/ca-bundle.crt";
        } ''
          curl --fail --location --max-redirs 20 \
            --data accept_license_agreement=accepted \
            --output "$out" \
            "https://www.segger.com/downloads/jlink/JLink_Linux_V970_x86_64.tgz"
        '';
    in {
      segger-jlink = prev.segger-jlink.overrideAttrs (_: {
        src = jlinkSrc;
      });
      segger-jlink-headless = prev.segger-jlink-headless.overrideAttrs (_: {
        src = jlinkSrc;
      });
    })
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
    # torrential is not in nixpkgs; build it from the sources pinned in flake.nix.
    (_final: prev: {
      torrential = prev.callPackage ../../pkgs/torrential {
        torrentialSrc = inputs.torrential-src;
        libtorrentSrc = inputs.libtorrent-src;
        trySignalSrc = inputs.try-signal-src;
      };
    })
    # SolidCraft is not in nixpkgs; package the upstream Linux release.
    (_final: prev: {
      solidcraft = prev.callPackage ../../pkgs/solidcraft {};
    })
    # EffectCraft is not in nixpkgs; package the upstream Linux release.
    (_final: prev: {
      effectcraft = prev.callPackage ../../pkgs/effectcraft {};
    })
    # BIMCraft is not in nixpkgs; package the upstream Linux release.
    (_final: prev: {
      bimcraft = prev.callPackage ../../pkgs/bimcraft {};
    })
  ];
}
