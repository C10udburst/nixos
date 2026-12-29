{
  config,
  lib,
  pkgs,
  inputs,
  helpers,
  ...
}: let
  cfg = config.features.gui.apps.browser.apps.media;
  browserEnabled = config.features.gui.apps.browser.apps.enable;
  icons = helpers.fromFlakeSet inputs.webicons;
  mkWebApp = import ../_mkwebapp.nix {inherit lib pkgs;};
in {
  options.features.gui.apps.browser.apps.media = lib.mkOption {
    type = lib.types.bool;
    default = browserEnabled && true;
  };

  config = lib.mkIf cfg {
    environment.systemPackages = [
      (mkWebApp {
        name = "Immich Photos";
        homelab = "photos";
        icon = icons.immich or "";
        size = "1240,760";
        categories = [
          "Graphics"
          "Photography"
        ];
      })
      (mkWebApp {
        name = "Spotify";
        url = "https://open.spotify.com";
        icon = icons.spotify or "";
        size = "1200,800";
        categories = [
          "AudioVideo"
          "Audio"
          "Music"
        ];
      })
      (mkWebApp {
        name = "YouTube Music";
        url = "https://music.youtube.com";
        icon = icons.youtube-music or "";
        size = "1200,800";
        categories = [
          "AudioVideo"
          "Audio"
          "Music"
        ];
      })
    ];
  };
}
