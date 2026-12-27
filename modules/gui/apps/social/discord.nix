{
  config,
  lib,
  inputs,
  ...
}: let
  cfg = config.features.gui.apps.social.discord;
  socialEnabled = config.features.gui.apps.social.enable;
in {
  options.features.gui.apps.social.discord = lib.mkOption {
    type = lib.types.bool;
    default = socialEnabled && true;
  };

  config = lib.mkMerge [
    {
      flake-file.inputs.nixcord = {
        url = "github:4evy/nixcord";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    }
    (lib.mkIf cfg {
      home-manager.users.cloudburst = {config, ...}: let
        c = config.lib.stylix.colors.withHashtag;
      in {
        imports = [inputs.nixcord.homeModules.default];

        programs.nixcord = {
          enable = true;
          discord.phoenix = {
            enable = true;
            clientMod = "sunbird";
          };
          config.plugins.sunbird = {
            better-folders = {
              enable = true;
              forceOpen = true;
              plainFolderIcons = true;
            };
            bigger-stream-preview.enable = true;
            call-timer.enable = true;
            character-counter.enable = true;
            clear-urls.enable = true;
            client-theme = {
              enable = true;
              color = c.base01;
            };
            fakenitro = {
              enable = true;
              renderOwnMessages = true;
            };
            favorite-anything.enable = true;
            fix-embeds.enable = true;
            game-activity-toggle.enable = true;
            gif-paste.enable = true;
            hide-composer-buttons.enable = true;
            member-count.enable = true;
            message-logger.enable = true;
            no-ads.enable = true;
            no-telemetry.enable = true;
            permissions-viewer.enable = true;
            platform-indicators.enable = true;
            send-timestamps.enable = true;
            server-details.enable = true;
            silent-typing.enable = true;
            unsuppress-embeds.enable = true;
            view-icons.enable = true;
            view-raw.enable = true;
          };
        };
      };
    })
  ];
}
