{
  config,
  inputs,
  lib,
  pkgs,
  self,
  ...
}: let
  inherit (lib) mapAttrs' mkEnableOption mkIf mkOption nameValuePair types;

  cfg = config.modules.t3code;
  user = config.users.users.ominit;
in {
  imports = [inputs.t3code.nixosModules.default];

  options.modules.t3code = {
    enable = mkEnableOption "the T3 Code server running as ominit";

    port = mkOption {
      type = types.port;
      description = "Port the T3 Code server listens on.";
    };

    links = mkOption {
      type = types.attrsOf types.port;
      default = {};
      description = "Local ports that forward to T3 Code on other hosts, by hostname. T3 Code only links environments over https, Tailscale or loopback.";
    };
  };

  config = mkIf cfg.enable {
    services.t3code = {
      enable = true;
      package = inputs.t3code.packages.${pkgs.stdenv.hostPlatform.system}.t3code-nightly;
      user = user.name;
      inherit (user) group;
      createUser = false;
      dataDir = "${user.home}/.t3";
      host = "0.0.0.0";
      inherit (cfg) port;
      environment = {
        HOME = user.home;
        T3CODE_TELEMETRY_ENABLED = "false";
      };
    };

    modules.autodeploy.gates.t3code = {
      units = ["t3code.service"];
      path = [pkgs.sqlite];
      script = ''
        runs=$(sqlite3 -readonly "${config.services.t3code.dataDir}/userdata/statev2.sqlite" \
          "select count(*) from orchestration_v2_projection_runs where status in ('queued', 'preparing', 'starting', 'running', 'waiting')")
        if [ "$runs" -gt 0 ]; then
          echo "$runs running"
          exit 1
        fi
      '';
    };

    systemd.tmpfiles.rules = ["d ${config.services.t3code.dataDir} 0700 ${user.name} ${user.group} -"];

    systemd.sockets =
      mapAttrs' (host: port:
        nameValuePair "t3code-link-${host}" {
          wantedBy = ["sockets.target"];
          listenStreams = ["127.0.0.1:${toString port}"];
        })
      cfg.links;

    systemd.services =
      {
        t3code = {
          unitConfig.RequiresMountsFor = [user.home];
          path = lib.mkAfter [
            "/run/wrappers"
            "${user.home}/.nix-profile"
            "/nix/profile"
            "${user.home}/.local/state/nix/profile"
            "/etc/profiles/per-user/${user.name}"
            "/nix/var/nix/profiles/default"
            "/run/current-system/sw"
          ];
        };
      }
      // mapAttrs' (host: _:
        nameValuePair "t3code-link-${host}" {
          serviceConfig.ExecStart = "${config.systemd.package}/lib/systemd/systemd-socket-proxyd ${host}:${toString self.nixosConfigurations.${host}.config.modules.t3code.port}";
        })
      cfg.links;
  };
}
