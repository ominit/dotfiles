{
  inputs,
  lib,
  pkgs,
}: let
  kraai = inputs.kraai.packages.${pkgs.stdenv.hostPlatform.system};
in {
  settingsType = (pkgs.formats.toml {}).type;
  readsSharedSkills = true;

  configure = cfg: {
    package = kraai.kraai;
    extraPackages = [kraai.kraai-acp];
    files = lib.optionalAttrs (cfg.agentFiles != []) {
      ".kraai/AGENTS.md" = {
        text = lib.concatMapStringsSep "\n\n" builtins.readFile cfg.agentFiles;
        clobber = true;
      };
    };
    tmpfiles = ["d %h/.kraai 0700 - - -"];
  };
}
