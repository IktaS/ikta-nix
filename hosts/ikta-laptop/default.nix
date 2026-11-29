{...}: {
  imports = [
    ./hardware.nix
    ./host-packages.nix
    ./mcsr.nix
  ];

  services.asusd.enable = true;

  # asusd.service has ReadOnlyPaths=/ and ReadWritePaths=/etc/asusd/, which
  # fails at step NAMESPACE if the dir doesn't exist (only created when a
  # config option like profileConfig/fanCurvesConfig is set).
  environment.etc."asusd/.keep".text = "";

  # iGPU/dGPU switching (Hybrid / Integrated / Ultimate modes)
  services.supergfxd.enable = true;
}
