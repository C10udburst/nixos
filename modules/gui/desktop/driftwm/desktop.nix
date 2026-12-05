{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.features.gui.desktop.driftwm;
  isSlow = config.features.core.hardware.slow or false;
  noctaliaEnabled = cfg.noctalia.enable or false;

  desktopMenu =
    [
      {
        action = "new_folder";
      }
      {
        action = "new_file";
      }
      {
        action = "new_launcher";
      }
      {
        separator = true;
      }
      {
        action = "paste";
        when = "clip";
      }
      {
        separator = true;
      }
      # the open_* built-ins break on the canvas: with no icon target they get
      # an empty path, so drive the CLI, which resolves the desktop dir itself
      {
        label = {
          en = "Open in Files";
          pl = "Otwórz w menedżerze plików";
        };
        icon = "system-file-manager";
        exec = "driftwm-desktop open-files";
      }
      {
        label = {
          en = "Open Terminal Here";
          pl = "Otwórz terminal tutaj";
        };
        icon = "utilities-terminal";
        exec = "driftwm-desktop open-terminal";
      }
      {
        separator = true;
      }
      {
        label = {
          en = "Layout";
          pl = "Układ";
        };
        icon = "view-grid";
        menu = "layout";
      }
      {
        separator = true;
      }
      {
        label = {
          en = "Icon Size";
          pl = "Rozmiar ikon";
        };
        menu = "icon_size";
      }
      {
        separator = true;
      }
      {
        action = "refresh";
      }
      {
        action = "toggle_hidden";
      }
      {
        separator = true;
      }
    ]
    # Canvas right-click is this menu now, so the launcher belongs inside it.
    ++ lib.optionals noctaliaEnabled [
      {
        label = {
          en = "App Launcher";
          pl = "Uruchamianie aplikacji";
        };
        icon = "system-search";
        exec = "noctalia msg panel-toggle launcher";
      }
    ]
    ++ [
      {
        label = {
          en = "Launch";
          pl = "Uruchom";
        };
        icon = "applications-all";
        menu = "apps";
      }
      {
        label = {
          en = "Views";
          pl = "Widoki";
        };
        icon = "video-display";
        menu = "views";
      }
    ];

  iconMenu = [
    {
      action = "launch";
      when = "file";
    }
    {
      action = "open";
      when = "dir";
    }
    {
      action = "open_with";
      when = "file";
    }
    {
      action = "open_in_files";
      when = "dir";
    }
    {
      action = "reveal";
      when = "file";
    }
    {
      action = "open_terminal_here";
      when = "dir";
    }
    {
      separator = true;
    }
    {
      action = "cut";
    }
    {
      action = "copy";
    }
    {
      action = "rename";
    }
    {
      separator = true;
    }
    {
      action = "trash";
    }
    {
      action = "delete_permanently";
    }
    {
      action = "properties";
    }
    {
      separator = true;
    }
    {
      label = {
        en = "Icon Size";
        pl = "Rozmiar ikon";
      };
      menu = "icon_size";
    }
  ];

  submenus = {
    layout = [
      {
        action = "rearrange_icons";
      }
      {
        action = "sort_by_name";
      }
      {
        action = "sort_by_type";
      }
      {
        action = "sort_by_size";
      }
      {
        action = "sort_by_date";
      }
      {
        separator = true;
      }
      {
        action = "reset_grid";
      }
      {
        action = "restore_positions";
      }
    ];

    views = [
      {
        label = {
          en = "Reset zoom";
          pl = "Resetuj zoom";
        };
        icon = "zoom-original";
        exec = "driftwm msg zoom 1.0";
      }
      {
        label = {
          en = "Go to 0 0";
          pl = "Idź do 0 0";
        };
        icon = "go-home";
        exec = "driftwm msg camera 0 0";
      }
      {
        label = {
          en = "Zoom to fit";
          pl = "Dopasuj zoom";
        };
        icon = "zoom-fit-best";
        exec = "driftwm msg action zoom-to-fit";
      }
      {
        label = {
          en = "Bookmarks";
          pl = "Zakładki";
        };
        menu = "bookmarks";
      }
    ];
  };

  dynamicMenus = [
    "apps"
    "open_with"
    "open_in"
    "icon_size"
    "bookmarks"
    "desktop_subdirs"
  ];

  allRows =
    desktopMenu
    ++ iconMenu
    ++ lib.concatLists (map (name: submenus.${name}) (lib.attrNames submenus));

  unknownMenus = lib.filter (
    name: !(builtins.elem name dynamicMenus || submenus ? ${name})
  ) (lib.unique (lib.filter (ref: ref != null) (map (row: row.menu or null) allRows)));

  tomlFormat = pkgs.formats.toml {};

  configToml =
    if unknownMenus == []
    then
      tomlFormat.generate "driftwm-desktop-config.toml" {
        desktop = {
          lang = "auto";
          icon_size = "md";
          icon_backing = 0.75;
          show_hidden = false;
          terminal = "konsole";
          icon_theme = "breeze-dark";
          gtk_theme = "";
          drag_threshold_px = 4;
          commit_idle_ms = 200;
          save_debounce_ms = 300;
          launch_debounce_ms = 800;
        };
        grid = {
          columns = 8;
          spacing = [
            140
            100
          ];
          origin = [
            (-350)
            250
          ];
        };
        menu = {
          max_depth = 4;
          show_icons = true;
          apps = {
            categories = [];
            limit = 25;
            show_icon = true;
            filter_key = true;
          };
        };
        desktop_menu = desktopMenu;
        icon_menu = iconMenu;
        menus = submenus;
      }
    else
      abort "driftwm-desktop: menu rows point at unknown submenus: ${
        lib.concatStringsSep ", " unknownMenus
      }. Add them to submenus, or to dynamicMenus if the desktop builds them.";
in {
  options.features.gui.desktop.driftwm.desktop = lib.mkOption {
    type = lib.types.bool;
    default = cfg.enable && (!isSlow);
  };

  config = lib.mkIf cfg.desktop {
    environment.systemPackages = lib.optionals (
      inputs ? driftwm-desktop
      && inputs.driftwm-desktop ? packages
      && inputs.driftwm-desktop.packages ? ${pkgs.stdenv.hostPlatform.system}
    ) [inputs.driftwm-desktop.packages.${pkgs.stdenv.hostPlatform.system}.default];

    home-manager.users.cloudburst.xdg.configFile."driftwm-desktop/config.toml".source = configToml;
  };
}
