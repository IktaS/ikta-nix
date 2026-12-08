{
  host,
  inputs,
  lib,
  ...
}: let
  vars = import ../../hosts/${host}/variables.nix;
  lucioleEnable = vars.lucioleEnable or true;
in {
  imports = [inputs.luciole.nixosModules.default];

  programs.luciole.enable = lucioleEnable;

  # Trash/restore and network locations (sftp, smb, webdav) in Luciole need
  # GVfs; the package alone does not enable the services.
  services.gvfs.enable = lucioleEnable;

  environment.sessionVariables = lib.mkIf lucioleEnable {
    TERMINAL = vars.terminal;
  };
}
