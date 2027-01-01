{inputs, ...}: {
  imports = [inputs.nix-relay.nixosModules.default];

  config = {
    services.nix-relay = {
      relay = "ws://localhost:10004";
      server = {
        enable = true;
        listen = "0.0.0.0:10004";
        cacheUrl = "http://mayohiga:10002";
        stateDir = "/data/services/nix-relay";
      };
      worker.enable = true;
      nixr.enable = true;
    };
  };
}
