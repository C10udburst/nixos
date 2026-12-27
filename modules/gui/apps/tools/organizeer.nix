{
  config,
  lib,
  pkgs,
  inputs,
  helpers,
  ...
}: let
  cfg = config.features.gui.apps.tools.organizeer;
  organizeerApp = helpers.fromFlakeAttr inputs.organizeer "app";
in {
  imports = [inputs.organizeer.nixosModules.default];

  options.features.gui.apps.tools.organizeer = lib.mkOption {
    type = lib.types.bool;
    default = config.features.gui.apps.tools.enable && true;
  };

  config = lib.mkMerge [
    {
      flake-file.inputs = {
        organizeer = {
          url = "git+ssh://git@github.com/C10udburst/Organizeer.git";
          #inputs.nixpkgs.follows = "nixpkgs"; #breaks gradle lock
        };
      };
    }
    (lib.mkIf cfg {
      services.organizeer-daemon.enable = true;
    })
    (lib.mkIf cfg {
      environment.systemPackages = [organizeerApp];
    })
  ];
}
