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

  environment.sessionVariables = {
    LD_PRELOAD = "${pkgs.jemalloc}/lib/libjemalloc.so.2";
    LD_LIBRARY_PATH = ["${pkgs.libXtst}/lib"];
  };
}
