{
  config,
  lib,
  ...
}: {
  options.features.gui.apps.social = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.features.gui.apps.enable && true;
    };
  };
}
