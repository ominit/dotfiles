{
  config,
  inputs,
  lib,
  pkgs,
}: {
  package = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
  settingsType = (pkgs.formats.json {}).type;

  defaults.settings = {
    attribution = {
      commit = "";
      pr = "";
    };
    apiKeyHelper = "${pkgs.coreutils}/bin/cat ${config.sops.secrets."cliproxyKey".path}";
    autoMemoryEnabled = false;
    env = {
      ANTHROPIC_BASE_URL = "http://makai:10014";
      CLAUDE_CODE_ENABLE_GATEWAY_MODEL_DISCOVERY = "1";
      API_TIMEOUT_MS = "600000";
    };
  };

  nixos.sops.secrets."cliproxyKey" = {
    owner = "ominit";
    mode = "0400";
  };

  configure = cfg: let
    json = pkgs.formats.json {};
    mcpConfig = json.generate "claude-mcp.json" {
      mcpServers = lib.mapAttrs (_: server:
        {
          type =
            if server ? url
            then "http"
            else "stdio";
        }
        // server)
      cfg.mcpServers;
    };
    flags = lib.optionals (cfg.mcpServers != {}) ["--mcp-config" "${mcpConfig}"];
    package =
      if flags == []
      then cfg.package
      else
        pkgs.writeShellScriptBin "claude" ''
          exec ${lib.getExe cfg.package} ${lib.escapeShellArgs flags} "$@"
        '';
  in {
    inherit package;

    files =
      lib.optionalAttrs (cfg.agentFiles != []) {
        ".claude/CLAUDE.md" = {
          text = lib.concatMapStringsSep "\n\n" builtins.readFile cfg.agentFiles;
          clobber = true;
        };
      }
      // lib.mapAttrs' (name: source:
        lib.nameValuePair ".claude/skills/${name}" {
          inherit source;
          clobber = true;
        })
      cfg.skills;

    etc = lib.optionalAttrs (cfg.settings != {}) {
      "claude-code/managed-settings.json".source = json.generate "claude-managed-settings.json" cfg.settings;
    };

    tmpfiles = [
      "d %h/.claude 0700 - - -"
      "d %h/.claude/skills 0700 - - -"
    ];
  };
}
