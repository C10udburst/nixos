{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.features.gui.apps.tools.social.teams;
  socialEnabled = config.features.gui.apps.tools.social.enable;
in {
  options.features.gui.apps.tools.social.teams = lib.mkOption {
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
        inputs.rusty-teams.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    })
  ];
}
