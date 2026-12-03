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

  # Only LD_LIBRARY_PATH is exported session-wide. Do NOT export LD_PRELOAD
  # (jemalloc) here: it is loaded into every process in the session, and its
  # RUNPATH points at the glibc it was built against. After a glibc bump that
  # breaks binaries from the new generation (e.g. systemd-boot's `nix-env`
  # during `nixos-rebuild boot`). Set it on the Minecraft launcher instead.
  environment.sessionVariables = {
    LD_LIBRARY_PATH = ["${pkgs.libXtst}/lib"];
  };
}
