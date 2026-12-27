{
  config,
  lib,
  pkgs,
  inputs,
  helpers,
  ...
}: let
  cfg = config.features.compat.nix-alien;
  nixAlienPkg = helpers.fromFlakeAttr inputs.nix-alien "nix-alien";
in {
  options.features.compat.nix-alien = lib.mkOption {
    type = lib.types.bool;
    default = config.features.compat.enable && true;
  };

  config = lib.mkMerge [
    {
      flake-file.inputs = {
        nix-alien = {
          url = "github:thiagokokada/nix-alien";
          inputs.nixpkgs.follows = "nixpkgs";
        };
      };
    }
    (lib.mkIf cfg {
      environment.systemPackages = [nixAlienPkg];
    })
  ];
}
