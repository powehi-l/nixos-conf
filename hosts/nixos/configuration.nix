{
  hostname,
  ...
}:
{
  imports = [
    ./hardware-configuration.nix
    ../../modules/base.nix
    ../../modules/desktop-gnome.nix
  ];

  networking.hostName = hostname;

  # Keep this at the NixOS release used for the first install of this machine.
  # If nixos-generate-config produced a different value, copy that value here.
  system.stateVersion = "25.11";
}

