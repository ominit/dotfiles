{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkIf mkOption types;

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

    systemd.services.t3code.unitConfig.RequiresMountsFor = [user.home];

    systemd.services.t3code.path = lib.mkAfter [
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
