{
  description = "ikta-nix";

  inputs = {
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";
    nixpkgs-unstable.url = "github:nixos/nixpkgs/nixpkgs-unstable";
    nvf.url = "github:notashelf/nvf";
    stylix.url = "github:danth/stylix/master";
    nix-flatpak.url = "github:gmodena/nix-flatpak?ref=latest";

    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Luciole is not packaged in nixpkgs. Do not add `inputs.nixpkgs.follows`
    # here: overriding an input changes the derivation hash and misses the
    # upstream binary cache (https://noctalia.cachix.org).
    luciole = {
      url = "github:noctalia-dev/luciole";
    };

    # Checking nixvim to see if it's better
    nixvim = {
      url = "github:nix-community/nixvim";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Google Antigravity (IDE)
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    zen-browser = {
      url = "github:0xc000022070/zen-browser-flake/beta";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    synfetch = {
      url = "github:SXSLVT/synfetch";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    fenix = {
      url = "github:nix-community/fenix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    alejandra = {
      url = "github:kamadorueda/alejandra";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mcsr-nixos = {
      # The upstream forgejo (git.uku3lig.net) is down: TCP connects but the TLS
      # handshake never completes. This is the author's GitHub mirror of the same
      # repository, pinned to the same commit as the previous flake.lock entry.
      url = "github:uku3lig/mcsr-nixos";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # torrential (https://github.com/IktaS/torrential) is not in nixpkgs.
    # Its own flake only exposes a devShell, so the package in ./pkgs/torrential
    # builds from these pinned sources. Update with `nix flake update torrential-*`.
    torrential-src = {
      url = "github:IktaS/torrential";
      flake = false;
    };
    # libtorrent is a submodule at vendor/libtorrent in torrential, and this is
    # the revision it pins. Flake input fetches do not include submodules, so
    # the package copies it in, along with libtorrent's own try_signal submodule.
    libtorrent-src = {
      url = "github:arvidn/libtorrent/v2.1.2";
      flake = false;
    };
    try-signal-src = {
      url = "github:arvidn/try_signal";
      flake = false;
    };
  };

  outputs = {
    nixpkgs,
    home-manager,
    nixvim,
    nix-flatpak,
    alejandra,
    ...
  } @ inputs: let
    system = "x86_64-linux";

    # One entry per machine: name -> { profile, username }.
    # The key doubles as the nixosConfiguration name and the OS hostname.
    devices = import ./hosts/devices.nix;

    mkNixosConfig = host: {
      profile,
      username ? host,
      ...
    }:
      nixpkgs.lib.nixosSystem {
        inherit system;
        specialArgs = {
          inherit inputs;
          inherit username;
          inherit host;
          inherit profile;
          inherit (inputs) mcsr-nixos;
        };
        modules = [
          ./modules/core/overlays.nix
          ./profiles/${profile}
          nix-flatpak.nixosModules.nix-flatpak
        ];
      };
  in {
    nixosConfigurations = builtins.mapAttrs mkNixosConfig devices;

    formatter.x86_64-linux = inputs.alejandra.packages.x86_64-linux.default;

    # `nix build .#torrential` — the same package the overlay puts in pkgs.
    packages.x86_64-linux.torrential = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/torrential {
      torrentialSrc = inputs.torrential-src;
      libtorrentSrc = inputs.libtorrent-src;
      trySignalSrc = inputs.try-signal-src;
    };

    # `nix build .#solidcraft` — the same package the overlay puts in pkgs.
    packages.x86_64-linux.solidcraft = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/solidcraft {};

    # `nix build .#effectcraft` — the same package the overlay puts in pkgs.
    packages.x86_64-linux.effectcraft = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/effectcraft {};

    # `nix build .#bimcraft` — the same package the overlay puts in pkgs.
    packages.x86_64-linux.bimcraft = nixpkgs.legacyPackages.${system}.callPackage ./pkgs/bimcraft {};
  };
}
