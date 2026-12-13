{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.features.gui.apps.tools.social.discord;
  socialEnabled = config.features.gui.apps.tools.social.enable;
in {
  options.features.gui.apps.tools.social.discord = lib.mkOption {
    type = lib.types.bool;
    default = socialEnabled && false;
  };

  config = lib.mkMerge [
    {
      flake-file.inputs.discord-phoenix = {
        url = "github:c10udburst-discord/DiscordPhoeNix";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    }
    (lib.mkIf cfg {
      environment.systemPackages = [
        inputs.discord-phoenix.packages.${pkgs.stdenv.hostPlatform.system}.default
      ];
    })
  ];
}
