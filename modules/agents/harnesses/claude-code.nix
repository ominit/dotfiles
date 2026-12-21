{
  config,
  inputs,
  lib,
  pkgs,
}: let
  claude-code = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system}.claude-code;
in {
  settingsType = (pkgs.formats.json {}).type;
  skillsDir = ".claude/skills";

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
      mcpServers =
        lib.mapAttrs (_: server:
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
      then claude-code
      else
        pkgs.writeShellScriptBin "claude" ''
          exec ${lib.getExe claude-code} ${lib.escapeShellArgs flags} "$@"
        '';
  in {
    inherit package;

    files = lib.optionalAttrs (cfg.agentFiles != []) {
      ".claude/CLAUDE.md" = {
        text = lib.concatMapStringsSep "\n\n" builtins.readFile cfg.agentFiles;
        clobber = true;
      };
    };

    etc = lib.optionalAttrs (cfg.settings != {}) {
      "claude-code/managed-settings.json".source = json.generate "claude-managed-settings.json" cfg.settings;
    };

    tmpfiles = ["d %h/.claude 0700 - - -"];
  };
}
