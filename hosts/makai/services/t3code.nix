{config, ...}: {
  config = {
    modules.t3code = {
      enable = true;
      port = 10009;
      links = {
        mayohiga = 20000;
        tianxuan-1 = 20002;
      };
    };

    services.t3code.environment = {
      CUA_DRIVER_RS_TELEMETRY_ENABLED = "0";
      XDG_RUNTIME_DIR = "/run/user/1000";
      DBUS_SESSION_BUS_ADDRESS = "unix:path=/run/user/1000/bus";
      WAYLAND_DISPLAY = "wayland-session";
      SWAYSOCK = "/run/user/1000/sway-ipc.sock";
    };

    modules.pangolin.resources.talkative-lesser-egyptian-jerboa = {
      name = "makai.t3code";
      domain = "makai.t3code.42nd.net";
      inherit (config.services.t3code) port;
      sso = false;
      healthPath = "/healthz";
    };
  };
}
