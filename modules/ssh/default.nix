{
  config,
  lib,
  pkgs,
  self,
  ...
}: let
  inherit (lib) attrValues filter filterAttrs mapAttrs mkEnableOption mkIf mkMerge mkOption types;

  cfg = config.modules.ssh;
  hostname = config.networking.hostName;

  others = mapAttrs (_: host: host.config.modules.ssh) (filterAttrs (name: _: name != hostname) self.nixosConfigurations);
in {
  options.modules.ssh = {
    hostKey = mkOption {
      type = types.nullOr types.str;
      default = null;
      description = "Public ed25519 host key of this host. Every other host pins it in known_hosts.";
    };

    userKey = {
      generate = mkEnableOption "generating the SSH key of ominit with `nix run .#generate`";

      path = mkOption {
        type = types.str;
        description = "Where sops-nix writes the generated private key.";
      };

      publicKey = mkOption {
        type = types.nullOr types.str;
        default = null;
        description = "Public SSH key of ominit on this host. Every other host running sshd authorizes it.";
      };
    };
  };

  config = mkMerge [
    {
      programs.ssh.knownHosts = mapAttrs (_: host: {publicKey = host.hostKey;}) (filterAttrs (_: host: host.hostKey != null) others);

      users.users.ominit.openssh.authorizedKeys.keys = mkIf config.services.openssh.enable (
        filter (key: key != null) (map (host: host.userKey.publicKey) (attrValues others))
      );
    }

    (mkIf cfg.userKey.generate {
      modules.generators.user-ssh = {
        runtimeInputs = [pkgs.openssh];
        script = ''ssh-keygen -q -t ed25519 -N "" -C "ominit@${hostname}" -f "$out/id_ed25519"'';
        files = {
          id_ed25519.sops = {
            inherit (cfg.userKey) path;
            owner = "ominit";
            group = "users";
            mode = "0400";
          };
          "id_ed25519.pub".secret = false;
        };
      };

      modules.ssh.userKey.publicKey = config.modules.generators.user-ssh.files."id_ed25519.pub".value;
    })
  ];
}
