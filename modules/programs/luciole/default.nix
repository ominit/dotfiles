{
  lib,
  config,
  ...
}: let
  inherit (lib) mkIf mkEnableOption mkOption types;

  pkg = "luciole";
  cfg = config.modules.programs."${pkg}";
in {
  config = mkIf cfg.enable {
    hjem.users."ominit" = {
      packages = [
        cfg.package
      ];
    };

    services.gvfs.enable = true;

    xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";

    xdg.portal = {
      extraPortals = [cfg.package];
      config.common."org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
    };
  };

  options.modules.programs."${pkg}" = {
    enable = mkEnableOption "enable luciole";
    package = mkOption {
      type = types.package;
      description = "luciole package to use";
    };
  };
}
