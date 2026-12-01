{inputs, ...}: {
  imports = [inputs.nix-relay.nixosModules.default];

  config = {
    services.nix-relay = {
      relay = "ws://mayohiga:10004";
      worker.enable = true;
      nixr.enable = true;
    };
  };
}
