# A Chrome/Chromium browser theme generated from Stylix's base16 palette
# via the jinja helper, plus Stylix's fonts as the browser's default web
# fonts.
{
  config,
  lib,
  pkgs,
  helpers,
  ...
}: let
  cfg = config.features.gui.apps.browser.theme;
  colors = config.lib.stylix.colors;
  fonts = config.stylix.fonts;

  # helpers.render writes $out as a single file; --load-extension wants
  # a directory containing manifest.json.
  theme = pkgs.linkFarm "base16-chrome-theme" [
    {
      name = "manifest.json";
      path = helpers.render "base16-chrome-theme" ./_templates/chrome-theme.j2 (
        helpers.cleanColors
        // {
          scheme_name = colors.scheme-name;
        }
      );
    }
  ];
in {
  options.features.gui.apps.browser.theme = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default =
        config.features.gui.apps.browser.enable
        && config.features.gui.theme.enable
        && true;
    };

    # Internal wiring so the extensions module can fold the theme into
    # its single --load-extension flag (Chromium keeps only the last
    # occurrence of a repeated switch).
    package = lib.mkOption {
      type = lib.types.nullOr lib.types.package;
      internal = true;
      default =
        if cfg.enable
        then theme
        else null;
    };
  };

  config = lib.mkIf (cfg.enable && config.stylix.enable) {
    # The full theme supersedes Stylix's built-in chromium target
    # (a lone BrowserThemeColor policy).
    stylix.targets.chromium.enable = lib.mkDefault false;

    home-manager.users.cloudburst = {
      # Keep the theme derivation reachable from the user profile
      # (the --load-extension string alone creates no dependency edge).
      home.packages = [theme];
    };

    # initialPrefs only lands in freshly created profiles.
    programs.chromium.initialPrefs.webkit.webprefs.fonts = {
      standard = fonts.sansSerif.name;
      sansserif = fonts.sansSerif.name;
      serif = fonts.serif.name;
      fixed = fonts.monospace.name;
    };
  };
}
