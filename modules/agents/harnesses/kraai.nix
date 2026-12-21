{
  inputs,
  lib,
  pkgs,
}: {
  package = inputs.kraai.packages.${pkgs.stdenv.hostPlatform.system}.kraai;
  settingsType = (pkgs.formats.toml {}).type;
  readsSharedSkills = true;

  configure = cfg: {
    package = cfg.package;
    files = lib.optionalAttrs (cfg.agentFiles != []) {
      ".kraai/AGENTS.md" = {
        text = lib.concatMapStringsSep "\n\n" builtins.readFile cfg.agentFiles;
        clobber = true;
      };
    };
    tmpfiles = ["d %h/.kraai 0700 - - -"];
  };
}
