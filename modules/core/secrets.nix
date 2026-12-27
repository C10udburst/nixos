{
  config,
  lib,
  pkgs,
  inputs,
  helpers,
  ...
}: let
  cfg = config.features.core.secrets;
  agenixPkg = helpers.fromFlake inputs.agenix;
in {
  options.features.core.secrets = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.features.core.enable && true;
    };
  };

  config = lib.mkMerge [
    {
      flake-file.inputs = {
        agenix = {
          url = "github:ryantm/agenix";
          inputs.nixpkgs.follows = "nixpkgs";
        };
      };
    }
    (lib.mkIf cfg.enable {
      environment.systemPackages = [
        agenixPkg
        pkgs.age
      ];
    })
  ];
}
