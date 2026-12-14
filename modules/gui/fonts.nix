{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.gui.fonts;
  guiEnabled = config.features.gui.enable;

  # Microsoft core fonts (Arial, Times New Roman, Courier New, Georgia,
  # Verdana, ...) plus metric-compatible clones for Calibri and Cambria.
  msFonts = with pkgs; [
    corefonts
    carlito
    caladea
  ];
  # Universal fallbacks for apps that resolve fonts by family name without
  # fontconfig (gpui's stack wants Noto Sans, DejaVu Sans, ...); Liberation
  # and JetBrains Mono round out the metric-compatible and monospace ends.
  commonFonts = with pkgs; [
    dejavu_fonts
    liberation_ttf
    noto-fonts
    nerd-fonts.jetbrains-mono
  ];
  fontDir = pkgs.symlinkJoin {
    name = "common-fonts";
    paths = msFonts ++ commonFonts;
  };
in {
  options.features.gui.fonts = lib.mkOption {
    type = lib.types.bool;
    default = guiEnabled && true;
  };

  config = lib.mkIf cfg {
    fonts.packages = msFonts;

    # gpui-based apps (e.g. rusty-teams) ignore fontconfig and only scan
    # hardcoded font directories, so expose the fonts via the XDG dir too.
    home-manager.users.cloudburst.home.file.".local/share/fonts".source = "${fontDir}/share/fonts";
  };
}
