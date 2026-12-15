{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.gui.apps.social.telegram;
  socialEnabled = config.features.gui.apps.social.enable;
in {
  options.features.gui.apps.social.telegram = lib.mkOption {
    type = lib.types.bool;
    default = socialEnabled && true;
  };

  config = lib.mkIf cfg {
    environment.systemPackages = [pkgs.ayugram-desktop];
  };
}
