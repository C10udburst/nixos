{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.features.gui.apps.brave.apps.other;
  braveEnabled = config.features.gui.apps.brave.apps.enable;
  icons = inputs.webicons.packages.${pkgs.stdenv.hostPlatform.system} or {};
  mkWebApp = import ../_mkwebapp.nix {inherit lib pkgs;};
  isVscode = config.features.gui.apps.editors.vscode.enable or false;
in {
  options.features.gui.apps.brave.apps.other = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = braveEnabled && true;
    };
    vscode = lib.mkOption {
      type = lib.types.bool;
      default = braveEnabled && (!isVscode);
    };
  };

  config = lib.mkIf cfg.enable {
    environment.systemPackages =
      [
        (mkWebApp {
          name = "XTB xStation 5";
          url = "https://xstation5.xtb.com/";
          icon = icons.xtb or "";
          size = "1280,850";
          categories = [
            "Office"
            "Finance"
          ];
        })
        (mkWebApp {
          name = "Fetlife DB";
          homelab = "fetlife";
          icon = icons.fetlife or "";
          size = "730,1000";
          categories = [
            "Network"
            "Chat"
          ];
        })
        (mkWebApp {
          name = "Pi Web";
          homelab = "pi";
          domain = "zeph.wilkins.pl.eu.org";
          icon = icons."pi-web" or "";
          categories = [
            "Development"
            "Utility"
          ];
        })
        (mkWebApp {
          name = "Pi Web statistics";
          homelab = "pi-dash";
          domain = "zeph.wilkins.pl.eu.org";
          icon = "preferences-system-windows-effect-showfps";
          categories = [
            "Development"
            "Utility"
          ];
        })
        (mkWebApp {
          name = "AI Inference Dashboard";
          homelab = "evo-x2";
          icon = "preferences-system-startup";
          categories = [
            "Network"
            "Utility"
          ];
        })
        (mkWebApp {
          name = "File Convert";
          homelab = "convert";
          icon = "format-convert-to-path";
          categories = [
            "Office"
            "Utility"
          ];
        })
      ]
      ++ lib.optionals (config.features.gui.apps.threed.enable or false) [
        (mkWebApp {
          name = "Gridfinity Cutout";
          url = "https://gridfinity-cutout.pages.dev/";
          icon = icons.gridfinity or "";
          categories = [
            "Graphics"
            "3DGraphics"
            "Utility"
          ];
        })
        (mkWebApp {
          name = "Fluidd - Qidi Plus4";
          url = "http://go/3d";
          icon = "printer";
          categories = [
            "Graphics"
            "3DGraphics"
            "Utility"
          ];
        })
      ]
      ++ lib.optionals (cfg.vscode) [
        (mkWebApp {
          name = "Code";
          homelab = "code";
          domain = "zeph.wilkins.pl.eu.org";
          icon = icons.vscode or "";
          categories = [
            "Development"
            "IDE"
            "TextEditor"
          ];
        })
      ];
  };
}
