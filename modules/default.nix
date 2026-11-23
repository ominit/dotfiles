{inputs, ...}: let
  inherit (inputs.self) lib;
  inherit (lib) filesIn;

  programs = filesIn ./programs;
  persistence = filesIn ./persistence;
in {
  imports = [./agents ./autodeploy ./ncro.nix ./pangolin ./t3code] ++ programs ++ persistence;
}
