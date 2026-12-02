{
  config,
  inputs,
  lib,
  multiverse,
  pkgs,
  ...
}: let
  inherit (lib) mkEnableOption mkOption nameValuePair types;

  cfg = config.modules.programs.agents;
  nixFiles = root:
    lib.mapAttrs' (name: _: nameValuePair (lib.removeSuffix ".nix" name) (root + "/${name}")) (
      lib.filterAttrs (name: type: type == "regular" && lib.hasSuffix ".nix" name) (builtins.readDir root)
    );
  harnesses = lib.mapAttrs (_: path: lib.callPackageWith {inherit config inputs lib multiverse pkgs;} path {}) (nixFiles ./harnesses);
  mcpServers = lib.mapAttrs (_: path: import path {inherit inputs lib pkgs;}) (nixFiles ./mcp);
  skills = lib.mapAttrs (name: _: ./skills + "/${name}") (
    lib.filterAttrs (_: type: type == "directory") (builtins.readDir ./skills)
  );
  enabledHarnesses = lib.mapAttrsToList (name: agent:
    harnesses.${name}.configure (agent
      // {
        inherit name;
        mcpServers = lib.getAttrs agent.mcpServers mcpServers;
        skills = lib.getAttrs agent.skills skills;
      })) (lib.filterAttrs (_: agent: agent.enable) cfg);
in {
  options.modules.programs.agents =
    lib.mapAttrs (name: harness: {
      enable = mkEnableOption name;

      package = mkOption {
        type = types.package;
        default = harness.package;
        description = "Package to install for ${name}.";
      };

      skills = mkOption {
        type = types.listOf (types.enum (builtins.attrNames skills));
        default = [];
        apply = lib.unique;
        description = "Skills to install for ${name}.";
      };

      agentFiles = mkOption {
        type = types.listOf types.path;
        default = [];
        description = "Instruction files to concatenate in order for ${name}.";
      };

      mcpServers = mkOption {
        type = types.listOf (types.enum (builtins.attrNames mcpServers));
        default = [];
        apply = lib.unique;
        description = "MCP servers to configure for ${name}. Authenticate separately on each host.";
      };

      settings = mkOption {
        type = harness.settingsType;
        default = {};
        description = "Native ${name} settings, overriding the generated defaults.";
      };
    })
    harnesses;

  config = lib.mkMerge (
    [
      {
        modules.programs.agents = lib.mapAttrs (name: harness:
          lib.mkMerge [
            {
              agentFiles = lib.mkMerge [
                (lib.mkBefore [./AGENTS.md])
                (lib.mkAfter [./skills/unslop/SKILL.md])
              ];
              mcpServers = ["notion"];
              skills = ["coderabbit" "frontend-design" "socratic-tutor"];
            }
            (lib.mkIf cfg.${name}.enable (harness.defaults or {}))
          ])
        harnesses;
      }
      (lib.mkIf (enabledHarnesses != []) {
        users.users.ominit.packages = map (harness: harness.package) enabledHarnesses;
        hjem.users.ominit.files = lib.mkMerge (map (harness: harness.files) enabledHarnesses);
        environment.etc = lib.mkMerge (map (harness: harness.etc or {}) enabledHarnesses);
        systemd.user.tmpfiles.users.ominit.rules = lib.concatMap (harness: harness.tmpfiles) enabledHarnesses;
      })
    ]
    ++ lib.mapAttrsToList (name: harness: lib.mkIf cfg.${name}.enable (harness.nixos or {})) harnesses
  );
}
