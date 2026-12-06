{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.gui.apps.editors.artcraft;
  editorsEnabled = config.features.gui.apps.editors.enable;
in {
  config = lib.mkIf cfg.enable {
    environment.systemPackages =
      lib.optionals cfg.gridcraft [pkgs.gridcraft]
      ++ lib.optionals cfg.wordcraft [pkgs.wordcraft]
      ++ lib.optionals cfg.deckcraft [pkgs.deckcraft];
  };

  options.features.gui.apps.editors.artcraft = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = editorsEnabled && true;
    };

    gridcraft = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable && true;
    };

    wordcraft = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable && true;
    };

    deckcraft = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable && true;
    };
  };
}
