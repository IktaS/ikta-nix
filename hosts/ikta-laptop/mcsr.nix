{
  pkgs,
  mcsr-nixos,
  ...
}: let
  mcsrPkgs = mcsr-nixos.packages.${pkgs.stdenv.hostPlatform.system};
in {
  environment.systemPackages = [
    pkgs.waywall
    mcsrPkgs.ninjabrain-bot
    mcsrPkgs.paceman-tracker
  ];

  # See hosts/ikta/mcsr.nix: exporting LD_PRELOAD session-wide breaks binaries
  # from a newer generation after a glibc bump. Scope jemalloc to Minecraft.
  environment.sessionVariables = {
    LD_LIBRARY_PATH = ["${pkgs.libXtst}/lib"];
  };
}
