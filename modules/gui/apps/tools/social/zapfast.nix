{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.gui.apps.tools.social.zapfast;
  socialEnabled = config.features.gui.apps.tools.social.enable;
in {
  options.features.gui.apps.tools.social.zapfast = lib.mkOption {
    type = lib.types.bool;
    default = socialEnabled && true;
  };

  config = lib.mkIf cfg {
    # zapfast is in nixpkgs since 26.11, no input needed.
    environment.systemPackages = [pkgs.zapfast];
  };
}
