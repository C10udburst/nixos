{
  config,
  lib,
  pkgs,
  ...
}: let
  devEnabled = config.features.gui.dev.documents.enable;
  cfg = config.features.gui.dev.documents.latex;
in {
  options.features.gui.dev.documents.latex = lib.mkOption {
    type = lib.types.bool;
    default = devEnabled && true;
  };

  config = lib.mkIf cfg {
    # texlive.combined.* schemes are deprecated for removal in 27.05.
    environment.systemPackages = [pkgs.texliveMedium];
  };
}
