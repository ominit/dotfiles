{
  inputs,
  config,
  pkgs,
  ...
}: {
  imports =
    [
      ./disko.nix
      {hardware.facter.reportPath = ./facter.json;}
      inputs.disko.nixosModules.default
    ]
    ++ (inputs.self.lib.filesIn ./services);

  config = {
    modules.programs = {
      agents = {
        kraai.enable = true;
        codex.enable = true;
        claude-code.enable = true;
        opencode.enable = true;
      };

      helix = {
        enable = true;
        package = pkgs.helix_git;
      };
      bat.enable = true;
      jujutsu.enable = true;
      zellij.enable = true;
      git = {
        enable = true;
        deltaPager = true;
      };
      nushell = {
        enable = true;
        extraSources = [./env-vars.nu];
      };
      btop.enable = true;
      yazi.enable = true;
    };

    environment.systemPackages = [pkgs.ghostty.terminfo];

    modules.autodeploy.enable = true;

    boot.loader.systemd-boot.enable = true;
    boot.loader.systemd-boot.configurationLimit = 5;
    boot.loader.efi.canTouchEfiVariables = true;
    boot.kernelPackages = pkgs.linuxPackages_cachyos-server;

    services.scx-loader.enable = true;
    services.scx-loader.config.default_sched = "scx_bpfland";

    fileSystems."/data".neededForBoot = true;

    environment.etc."machine-id".text = "9dc9a15f81a84afc4e83390910cf1a26\n";

    modules.persistence.directories.journal = {
      source = "/data/system/journal";
      target = "/var/log/journal";
    };
    # journald must start writing to disk after the journal bind mount exists
    systemd.services.systemd-journal-flush.after = ["persistence-bind-mounts.service"];

    modules.ssh = {
      hostKey = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAICYLAtQ/b4b9Mnnhs3Y7Ch/RbguaWN4/yfLO41WHjCfS";
      userKey = {
        generate = true;
        path = "/data/home/ominit/.ssh/id_ed25519";
      };
    };

    services.openssh = {
      enable = true;
      hostKeys = [
        {
          type = "ed25519";
          path = "/data/system/ssh/ssh_host_ed25519_key";
        }
      ];
    };

    sops.defaultSopsFile = ./../../secrets/tianxuan-1.yaml;
    sops.secrets."hashedPassword".neededForUsers = true;

    users.mutableUsers = false;
    users.users."ominit" = {
      isNormalUser = true;
      extraGroups = ["wheel"];
      shell = config.modules.programs.nushell.package;
      hashedPasswordFile = config.sops.secrets."hashedPassword".path;
      packages = with pkgs; [
        nh
        ripgrep
        jq
        gh
      ];
    };

    systemd.tmpfiles.rules = [
      "d /data/dotfiles 2700 ${config.users.users.ominit.name} ${config.users.users.ominit.group} -"
      "d /data/system/ssh 0750 root root -"
      "d /home/ominit/.cache - ominit users -"
      "d /home/ominit/.ssh - ominit users -"
      "d /home/ominit/.config/nushell - ominit users -"
      "d /home/ominit/.config/ - ominit users -"
    ];

    modules.persistence.directories.ominit-home = {
      source = "/data/home/ominit";
      target = "/home/ominit";
      user = "ominit";
      group = "users";
      mode = "0700";
    };

    nix.settings = {
      trusted-users = ["root" "ominit"];
      keep-outputs = true;
    };
    nix.channel.enable = false;

    boot.binfmt.emulatedSystems = ["aarch64-linux"];

    zramSwap.enable = true;
    systemd.oomd.enableSystemSlice = true;
    boot.kernelParams = ["zswap.enabled=0"];
    boot.kernelModules = ["tcp_bbr"];
    boot.kernel.sysctl = {
      "vm.swappiness" = 180;
      "vm.page-cluster" = 0;
      "net.core.default_qdisc" = "fq";
      "net.ipv4.tcp_congestion_control" = "bbr";
    };

    systemd.services.nix-daemon.serviceConfig = {
      CPUWeight = 25;
      Nice = 10;
    };
    nix.daemonCPUSchedPolicy = "batch";
    nix.daemonIOSchedClass = "idle";

    nix.optimise = {
      automatic = true;
    };

    nix.gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 21d";
    };

    # when less than 30GB
    # free until 70GB free
    nix.extraOptions = ''
      min-free = ${toString (30 * 1024 * 1024 * 1024)}
      max-free = ${toString (70 * 1024 * 1024 * 1024)}
    '';

    system.stateVersion = "26.11";
  };
}
