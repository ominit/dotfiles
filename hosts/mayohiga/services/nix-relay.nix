{
  inputs,
  config,
  ...
}: {
  imports = [inputs.nix-relay.nixosModules.default];

  config = {
    services.nix-relay = {
      relay = "ws://localhost:${toString config.services.nix-relay.server.port}";
      server = {
        enable = true;
        port = 10004;
        cacheUrl = "http://mayohiga:10002";
      };
      worker.enable = true;
      nixr.enable = true;
    };
  };
}
