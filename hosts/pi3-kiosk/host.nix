{
  nixos = {
    networking.hostName = "pi3-kiosk";
    networking.firewall.enable = true;
    # Keep temporary IPv6 addresses, but prefer the stable ULA for connections.
    networking.tempAddresses = "enabled";

    boot.loader = {
      generic-extlinux-compatible.enable = true;
      grub.enable = false;
    };
  };
}
