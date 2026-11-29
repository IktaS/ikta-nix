# Registry of machines managed by this flake.
#
# Each entry becomes a nixosConfiguration of the same name, and must also be
# the machine's OS hostname (modules/core/network.nix sets networking.hostName
# from the host argument). The matching hardware/variables live in hosts/<name>/.
#
#   nixos-rebuild switch --flake .#ikta
#   nh os switch --hostname ikta-laptop
#
# `profile` selects the GPU profile from profiles/ (amd, nvidia, intel,
# nvidia-laptop, amd-nvidia-hybrid, vm).
{
  ikta = {
    profile = "nvidia";
    username = "ikta";
  };

  ikta-laptop = {
    profile = "amd-nvidia-hybrid";
    username = "ikta-laptop";
  };
}
