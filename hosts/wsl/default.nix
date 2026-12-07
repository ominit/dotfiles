{
  pkgs,
  inputs,
  config,
  ...
}: {
  imports = [
    inputs.nixos-wsl.nixosModules.default
  ];

  config = {
    modules.programs = {
      helix = {
        enable = true;
        package = pkgs.helix_git;
      };
      bat.enable = true;
      git = {
        enable = true;
        deltaPager = true;
      };
      nushell.enable = true;
      btop.enable = true;
      yazi.enable = true;
      jujutsu.enable = true;
      zellij.enable = true;
    };

    modules.autodeploy = {
      enable = true;
      mode = "boot";
    };

    environment.variables = {
      EDITOR = "hx";
    };

    nix.settings.trusted-users = ["root" "ominit"];

    users.users."ominit" = {
      isNormalUser = true;
      extraGroups = ["wheel"];
      shell = config.modules.programs.nushell.package;
      packages = with pkgs; [
        nh
      ];
    };

    modules.ssh.userKey.publicKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJ0KtEKf415TSy1cD+ED/33V7YTtY/I7FZjNR/FNpzXf ominit@wsl";

    wsl.enable = true;
    wsl.defaultUser = "ominit";

    boot.binfmt.emulatedSystems = ["aarch64-linux"];
    wsl.interop.register = true;

    nix.optimise = {
      automatic = true;
    };

    nix.gc = {
      automatic = true;
      options = "--delete-older-than 30d";
    };

    # when less than 10GB
    # free until 30GB free
    nix.extraOptions = ''
      min-free = ${toString (10 * 1024 * 1024 * 1024)}
      max-free = ${toString (30 * 1024 * 1024 * 1024)}
    '';

    system.stateVersion = "25.05";
  };
}
