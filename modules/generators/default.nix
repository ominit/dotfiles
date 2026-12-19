{
  config,
  lib,
  pkgs,
  ...
}: let
  inherit (lib) concatMapAttrs filterAttrs getExe mapAttrs mapAttrs' mkOption nameValuePair removeSuffix types;

  cfg = config.modules.generators;
  hostname = config.networking.hostName;

  secretsFile = "secrets/${hostname}.yaml";
  publicDir = "vars/${hostname}";

  fileModule = generator: {name, ...}: {
    options = {
      secret = mkOption {
        type = types.bool;
        default = true;
        description = "Encrypt the file into the `generators` key of ${secretsFile} and deploy it with sops-nix. Public files are committed to ${publicDir} instead.";
      };

      sops = mkOption {
        type = types.attrs;
        default = {};
        description = "Extra sops-nix options for a secret file.";
      };

      value = mkOption {
        type = types.str;
        readOnly = true;
        description = "Contents of a public file, without the trailing newline.";
      };
    };

    config.value = removeSuffix "\n" (builtins.readFile (./../.. + "/${publicDir}/${generator}/${name}"));
  };

  generatorType = types.submodule ({name, ...}: {
    options = {
      runtimeInputs = mkOption {
        type = types.listOf types.package;
        default = [];
        description = "Packages on the script's PATH.";
      };

      script = mkOption {
        type = types.lines;
        description = "Bash script that writes every file in `files` into `$out`.";
      };

      files = mkOption {
        type = types.attrsOf (types.submodule (fileModule name));
        description = "Files the script produces.";
      };
    };
  });
in {
  options.modules.generators = mkOption {
    type = types.attrsOf generatorType;
    default = {};
    description = "Secrets and public values created by `nix run .#generate` instead of by hand.";
  };

  config = {
    sops.secrets =
      concatMapAttrs (generator: spec:
        mapAttrs' (file: fileCfg:
          nameValuePair "${generator}/${file}" ({
              sopsFile = ./../.. + "/${secretsFile}";
              key = "generators/${generator}/${file}";
            }
            // fileCfg.sops))
        (filterAttrs (_: fileCfg: fileCfg.secret) spec.files))
      cfg;

    system.build.generators = pkgs.writeText "generators.json" (builtins.toJSON {
      inherit secretsFile publicDir;
      generators =
        mapAttrs (name: spec: {
          script = getExe (pkgs.writeShellApplication {
            name = "generator-${name}";
            inherit (spec) runtimeInputs;
            excludeShellChecks = ["SC2154"];
            text = spec.script;
          });
          files = mapAttrs (_: fileCfg: {inherit (fileCfg) secret;}) spec.files;
        })
        cfg;
    });
  };
}
