{
  inputs,
  pkgs,
  config,
  system,
  ...
}: let
  packages = import ./packages.nix {
    inherit inputs pkgs system;
  };
in {
  users.users.ominit = {
    isNormalUser = true;
    description = "ominit";
    extraGroups = ["networkmanager" "wheel"];
    shell = config.modules.programs.nushell.package;
    packages = packages;
  };

  modules.ssh.userKey.publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIK1Vj5MoiiaBQzdEEXGP6zVQbszLDLHKKVB1E5SZWETg ominit@eientei";
}
