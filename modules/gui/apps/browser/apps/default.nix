{
  config,
  lib,
  ...
}: {
  options.features.gui.apps.browser.apps = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = config.features.gui.apps.browser.enable;
    };
  };
}
