{
  config,
  lib,
  pkgs,
  inputs,
  helpers,
  ...
}: let
  cfg = config.features.gui.apps.social.teams;
  socialEnabled = config.features.gui.apps.social.enable;
in {
  options.features.gui.apps.social.teams = lib.mkOption {
    type = lib.types.bool;
    default = socialEnabled && true;
  };

  config = lib.mkMerge [
    {
      flake-file.inputs.rusty-teams = {
        url = "github:danieldaeschle/rusty-teams";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    }
    (lib.mkIf cfg {
      environment.systemPackages = [
        (helpers.fromFlake inputs.rusty-teams)
      ];
    })
  ];
}
