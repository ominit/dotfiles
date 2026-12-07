{lib, ...}: {
  perSystem = {pkgs, ...}: {
    apps.generate = {
      type = "app";
      meta.description = "Run the generators of every host whose outputs are missing";
      program = lib.getExe (pkgs.writeShellApplication {
        name = "generate";
        runtimeInputs = [pkgs.nushell pkgs.sops];
        text = ''exec nu --no-config-file ${../modules/generators/generate.nu} "$@"'';
      });
    };
  };
}
