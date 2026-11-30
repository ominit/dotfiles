{
  inputs,
  lib,
  config,
  ...
}: let
  inherit (lib) mkIf mkEnableOption mkOption types;

  pkg = "luciole";
  cfg = config.modules.programs."${pkg}";
in {
  config = mkIf cfg.enable {
    hjem.extraModules = [inputs.luciole.hjemModules.default];

    hjem.users."ominit".programs.luciole = {
      enable = true;
      package = cfg.package;
      settings = {
        schema_version = 1;
        browser = {
          always_show_full_path = true;
          always_show_status_bar = true;
          always_show_tab_bar = false;
          background_opacity = 0.8;
          chooser_show_hidden = true;
          chooser_show_preview = true;
          chooser_sort_by = "modified";
          chooser_start_folder = "last";
          directories_first = false;
          remember_folder_views = true;
          show_hidden = true;
          show_modified_caption = true;
          show_network = false;
          show_preview = true;
          show_recent = false;
          show_sidebar_button = false;
          show_size_caption = true;
          show_type_column = false;
          sidebar_width = 192;
          single_click_location_edit = true;
          sort_by = "modified";
          thumbnail_policy = "all";
        };
      };
    };

    services.gvfs.enable = true;

    xdg.mime.defaultApplications."inode/directory" = "dev.noctalia.luciole.desktop";

    programs.niri.useNautilus = false;

    xdg.portal = {
      extraPortals = [cfg.package];
      config = {
        common."org.freedesktop.impl.portal.FileChooser" = ["luciole" "gtk"];
        niri."org.freedesktop.impl.portal.FileChooser" = lib.mkForce ["luciole" "gtk"];
      };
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
