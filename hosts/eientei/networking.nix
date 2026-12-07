{...}: {
  services.openssh.enable = true;
  modules.ssh.hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIL3aCSb48qJRWuPvC50zLFOUnEKJfTayQxUHsdw5Cz45";
  # services.tzupdate.enable = true;
  time.timeZone = "America/New_York";
  services.netbird.enable = true;

  networking.networkmanager.enable = true;
  networking.dhcpcd.enable = false; # conflicts with network manager, it is enabled through nixos-facter.
}
