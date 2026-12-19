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
  skillsOption = description:
    mkOption {
      type = types.listOf (types.enum (builtins.attrNames skills));
      default = [];
      apply = lib.unique;
      inherit description;
    };
  sharedSkillsDir = ".agents/skills";
  skillFiles = dir: names:
    lib.listToAttrs (map (name:
        nameValuePair "${dir}/${name}" {
          source = skills.${name};
          clobber = true;
        })
      names);

  enabled = lib.filterAttrs (name: _: cfg.${name}.enable) harnesses;
  ownSkills = name: harness:
    if harness.readsSharedSkills or false
    then lib.subtractLists cfg.skills cfg.${name}.skills
    else lib.unique (cfg.skills ++ cfg.${name}.skills);
  enabledHarnesses =
    lib.mapAttrsToList (name: harness:
      harness.configure (cfg.${name}
        // {
          inherit name;
          mcpServers = lib.getAttrs cfg.${name}.mcpServers mcpServers;
        })
      // lib.optionalAttrs (harness ? skillsDir) {
        skillFiles = skillFiles harness.skillsDir (ownSkills name harness);
        skillTmpfiles = ["d %h/${harness.skillsDir} 0700 - - -"];
      })
    enabled;
  sharedSkillsUsed = lib.any (harness: harness.readsSharedSkills or false) (lib.attrValues enabled);
in {
  options.modules.programs.agents =
    lib.mapAttrs (name: harness:
      {
        enable = mkEnableOption name;

        package = mkOption {
          type = types.package;
          default = harness.package;
          description = "Package to install for ${name}.";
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
      }
      // lib.optionalAttrs (harness ? skillsDir) {
        skills = skillsOption "Skills to install only for ${name}, on top of the shared skills.";
      })
    harnesses
    // {
      skills = skillsOption "Skills shared by every enabled harness. Harnesses that read ~/${sharedSkillsDir} get them from there, the rest get a copy in their own skills directory.";
    };

  config = lib.mkMerge (
    [
      {
        modules.programs.agents =
          lib.mapAttrs (name: harness:
            lib.mkMerge [
              {
                agentFiles = lib.mkMerge [
                  (lib.mkBefore [./AGENTS.md])
                  (lib.mkAfter [./skills/unslop/SKILL.md])
                ];
                mcpServers = ["notion" "linear"];
              }
              (lib.mkIf cfg.${name}.enable (harness.defaults or {}))
            ])
          harnesses
          // {
            skills = ["coderabbit" "frontend-design" "linear" "socratic-tutor"];
          };
      }
      (lib.mkIf (enabledHarnesses != []) {
        users.users.ominit.packages = map (harness: harness.package) enabledHarnesses;
        hjem.users.ominit.files = lib.mkMerge (
          map (harness: harness.files // harness.skillFiles or {}) enabledHarnesses
          ++ lib.optional sharedSkillsUsed (skillFiles sharedSkillsDir cfg.skills)
        );
        environment.etc = lib.mkMerge (map (harness: harness.etc or {}) enabledHarnesses);
        systemd.user.tmpfiles.users.ominit.rules =
          lib.concatMap (harness: harness.tmpfiles ++ harness.skillTmpfiles or []) enabledHarnesses
          ++ lib.optionals sharedSkillsUsed [
            "d %h/.agents 0700 - - -"
            "d %h/${sharedSkillsDir} 0700 - - -"
          ];
      })
    ]
    ++ lib.mapAttrsToList (name: harness: lib.mkIf cfg.${name}.enable (harness.nixos or {})) harnesses
  );
}
