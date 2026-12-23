{
  config,
  lib,
  pkgs,
  helpers,
  ...
}: let
  threedEnabled = config.features.gui.apps.threed.enable;
  cfg = config.features.gui.apps.threed.solidcraft;

  inherit (helpers) cleanColors;
  stylixEnabled = config.stylix.enable or false;

  # Stylix base16 palette as "#rrggbb", keyed base00..base0F.
  hex = key: "#${cleanColors.${key}}";

  # A solidcraft-theme/1 file that maps SolidCraft's UI tokens onto Stylix's
  # base16 palette. Tokens left out (3D workspace ramps, icon art) keep the
  # base palette named by `base`.
  theme = {
    format = "solidcraft-theme/1";
    name = "Stylix";
    base =
      if config.stylix.polarity == "light"
      then "light"
      else "dark";
    colors = {
      # Surfaces and chrome
      app_bar = hex "base00";
      toolbar = hex "base00";
      panel = hex "base00";
      panel_header = hex "base01";
      dialog_bg = hex "base00";
      dialog_body = hex "base00";
      dialog_footer = hex "base00";
      overlay = hex "base00";
      field = hex "base01";
      control_fill = hex "base01";
      timeline = hex "base01";
      timeline_item = hex "base01";
      hover = hex "base02";
      app_bar_tab_active = hex "base02";
      viewport_top = hex "base00";
      viewport_bottom = hex "base00";
      grid = hex "base01";
      grid_major = hex "base02";

      # Borders and separators
      border = hex "base02";
      dialog_border = hex "base02";
      control_border = hex "base02";
      navigator_border = hex "base02";
      app_bar_separator = hex "base02";
      dialog_rule = hex "base02";

      # Text
      text = hex "base05";
      app_bar_text = hex "base05";
      dialog_label = hex "base05";
      icon = hex "base05";
      navigator_text = hex "base05";
      text_dim = hex "base04";
      form_dim = hex "base04";
      timeline_marker = hex "base04";
      origin_point = hex "base04";

      # Accent and accent-driven highlights
      accent = hex "base0D";
      chip = hex "base0D";
      manipulator = hex "base0D";
      box_window = hex "base0D";
      form_primary = hex "base0D";
      sketch_point_free = hex "base0D";
      sel_edge = hex "base0D";
      sel_edge_rim = hex "base0D";
      sel_vertex = hex "base0D";
      hover_edge = hex "base0D";
      body_edge = hex "base0D";
      hover_profile_edge = hex "base0D";
      sel_profile_edge = hex "base0D";

      # Selection
      sel_face = hex "base02";
      selected_bg = hex "base02";
      selected_ink = hex "base05";
      body_selected = hex "base02";

      # Semantic colours
      error = hex "base08";
      form_error = hex "base08";
      timeline_item_error = hex "base08";
      warning = hex "base09";
      form_success = hex "base0B";
      agent_ok = hex "base0B";
      agent_busy = hex "base0D";

      # 3D axes: X red, Y green, Z blue
      axis_x = hex "base08";
      axis_y = hex "base0B";
      axis_z = hex "base0D";
    };
  };

  themeFile = pkgs.writeTextFile {
    name = "solidcraft-stylix-theme.json";
    text = builtins.toJSON theme;
  };

  # SolidCraft has no Stylix target, so the generated theme is handed to it via
  # the `--theme-file` launch flag, which the app follows for the run. The
  # desktop entries are repointed at the wrapper so launchers use it too.
  solidcraftPackage =
    if stylixEnabled
    then
      pkgs.symlinkJoin {
        name = "solidcraft-stylix";
        paths = [pkgs.solidcraft];
        nativeBuildInputs = [
          pkgs.makeWrapper
          pkgs.gnused
        ];
        postBuild = ''
          rm -f $out/bin/solidcraft
          makeWrapper ${pkgs.solidcraft}/bin/solidcraft $out/bin/solidcraft \
            --append-flag "--theme-file" \
            --append-flag "${themeFile}"
          for desktop in $out/share/applications/*.desktop; do
            sed -i \
              -e "s|^Exec=solidcraft |Exec=$out/bin/solidcraft |" \
              -e "s|^TryExec=solidcraft$|TryExec=$out/bin/solidcraft|" \
              "$desktop"
          done
        '';
      }
    else pkgs.solidcraft;
in {
  options.features.gui.apps.threed.solidcraft = lib.mkOption {
    type = lib.types.bool;
    default = threedEnabled && true;
  };

  config = lib.mkIf cfg {
    environment.systemPackages = [solidcraftPackage];
  };
}
