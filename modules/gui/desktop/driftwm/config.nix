{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.gui.desktop.driftwm;
  isSlow = config.features.core.hardware.slow or false;
  isTouchscreen = config.features.core.hardware.touchscreen or false;
  noctaliaEnabled = config.features.gui.desktop.driftwm.noctalia.enable or false;
  desktopEnabled = config.features.gui.desktop.driftwm.desktop or false;

  # keybinding help menu shown on mod+f1 (uses the rofi -> noctalia dmenu compat shim)
  helpDmenu = pkgs.writeShellApplication {
    name = "driftwm-help-dmenu";
    runtimeInputs = [(pkgs.python3.withPackages (ps: [ps.tomli]))];
    text = ''
      exec python ${./_help-dmenu.py} "$@"
    '';
  };

  # function that generates keybindings for all 4 directions, including arrows and wasd
  genDirectionalBindings = keyPrefix: commandPrefix:
    lib.listToAttrs (
      map
      (direction: {
        name = "${keyPrefix}+${direction.key}";
        value = "${commandPrefix} ${direction.value}";
      })
      [
        {
          key = "up";
          value = "up";
        }
        {
          key = "down";
          value = "down";
        }
        {
          key = "left";
          value = "left";
        }
        {
          key = "right";
          value = "right";
        }
        {
          key = "w";
          value = "up";
        }
        {
          key = "s";
          value = "down";
        }
        {
          key = "a";
          value = "left";
        }
        {
          key = "d";
          value = "right";
        }
      ]
    );
in {
  options.features.gui.desktop.driftwm = {
    extracmds = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [];
    };
    extraConfig = lib.mkOption {
      type = lib.types.attrs;
      default = {};
    };
  };

  config = lib.mkIf cfg.enable {
    home-manager.users.cloudburst = {config, ...}: let
      colors = config.lib.stylix.colors;
      tomlFormat = pkgs.formats.toml {};

      bookmarkBindings = builtins.listToAttrs (
        lib.flatten (
          map (i: [
            {
              name = "mod+${toString i}";
              value = "go-to-bookmark area-${toString i}";
            }
            {
              name = "mod+shift+${toString i}";
              value = "set-bookmark area-${toString i}";
            }
          ]) (lib.range 0 9)
        )
      );

      mousePassApps = [
        "blender"
        "Mayo"
        "org.nomacs.ImageLounge"
        "brave-browser"
        "org.freecad.FreeCAD"
        "OrcaSlicer"
      ];

      noctaliaKeybindings = lib.optionalAttrs noctaliaEnabled (
        {
          "mod+tab" = "spawn noctalia msg panel-toggle launcher \"/wind \"";
          "mod+space" = "spawn noctalia msg panel-toggle launcher";
          "mod+return" = "spawn noctalia msg panel-toggle launcher";
          "mod+slash" = "spawn noctalia msg panel-toggle launcher \"/\"";
          "mod+n" = "spawn noctalia msg panel-toggle control-center notifications";
          "mod+v" = "spawn noctalia msg panel-toggle clipboard";
          "mod+period" = "spawn noctalia msg panel-toggle launcher \"/emo \"";
          "mod+alt+period" = "spawn noctalia msg panel-toggle launcher \"/uni \"";
          "mod+escape" = "spawn noctalia msg panel-toggle session";
          "mod+f11" = "spawn ${pkgs.writeShellScript "driftwm-fullscreen-toggle" ''
            #!/usr/bin/env bash
            noctalia msg bar-toggle main
            noctalia msg dock-toggle
          ''}";
          "mod+l" = "spawn noctalia msg session lock";
          "mod+r" = "spawn noctalia msg panel-toggle control-center";
          "mod+m" = "spawn noctalia msg panel-toggle cloudburst/driftwm:minimap";
          "mod+p" = "spawn noctalia msg panel-open control-center media";
          "XF86MonBrightnessUp" = "spawn noctalia msg brightness-up";
          "XF86MonBrightnessDown" = "spawn noctalia msg brightness-down";
        }
        // lib.optionalAttrs (!isSlow) {
          "mod+f12" = "spawn noctalia msg panel-toggle umedbazarov/crashes:panel";
        }
      );

      directionalBindings =
        genDirectionalBindings "mod" "center-nearest"
        // genDirectionalBindings "mod+shift" "pan-viewport"
        // genDirectionalBindings "mod+alt" "move-to-snap"
        // genDirectionalBindings "mod+alt+shift" "nudge-window"
        // genDirectionalBindings "mod+ctrl" "grow-window"
        // genDirectionalBindings "mod+ctrl+shift" "shrink-window";

      baseKeybindings =
        {
          "ctrl+alt+t" = "exec konsole";
          "ctrl+shift+escape" = "exec plasma-systemmonitor";

          "XF86Calculator" = "exec qalculate-qt";
          "XF86Search" = "exec brave";
          "XF86WWW" = "exec brave";
          "XF86Mail" = "exec brave https://mail.google.com";
          "XF86AudioRaiseVolume" = "spawn pamixer -i 5";
          "XF86AudioLowerVolume" = "spawn pamixer -d 5";
          "XF86AudioMute" = "spawn pamixer -t";

          "mod+Print" = "spawn driftwm msg screenshot window -o - | wl-copy";
          "alt+f4" = "close-window";
          "mod+g" = "fill-window";
          "mod+equal" = "zoom-in";
          "mod+minus" = "zoom-out";
          "mod+f2" = "spawn plasmawindowed org.kde.plasma.kickoff";
          "mod+q" = "close-window";
          "mod+e" = "exec dolphin";
          "mod+f1" = "spawn ${helpDmenu}/bin/driftwm-help-dmenu";
          "mod+f10" = "exec nm-connection-editor";
        }
        // lib.optionalAttrs config.features.gui.services.voxtype.enable or false {
          "mod+shift+return" = "exec voxtype record toggle";
        };

      windowRules =
        [
          {
            title = "winit window";
            widget = true;
          }
          {
            app_id = "Waydroid";
            decoration = "server";
          }
          {
            app_id = "waydroid.*";
            decoration = "server";
          }
        ]
        ++ lib.mapAttrsToList
        (appId: _: {
          app_id = appId;
          pass_mouse = [
            "alt+left"
            "alt+middle"
            "alt+right"
          ];
        })
        (
          lib.listToAttrs (
            map (app: {
              name = app;
              value = "";
            })
            mousePassApps
          )
        )
        ++ lib.optionals desktopEnabled [
          {
            app_id = "driftwm.desktop";
            title = "driftwm-desktop-icon-*";
            widget = "movable";
            decoration = "none";
          }
        ]
        ++ lib.optionals cfg.stevia [
          {
            # stevia's wlr-layer-shell namespace
            app_id = "osk";
            pinned_to_screen = true;
          }
        ];

      driftwmConfig =
        lib.recursiveUpdate {
          mod_key = "super";
          autostart =
            cfg.extracmds
            ++ lib.optional isTouchscreen "auto-rotate"
            ++ lib.optional noctaliaEnabled "noctalia"
            ++ lib.optional desktopEnabled "driftwm-desktop";
          window_placement = "auto";
          env = {
            "_JAVA_AWT_WM_NONREPARENTING" = "1";
            "QT_QPA_PLATFORM" = "wayland;xcb";
          };
          input = {
            keyboard = {
              layout = "pl";
              num_lock = true;
            };
            mouse = {
              accel_speed = 0.1;
              accel_profile = "adaptive";
            };
            trackpad = {
              accel_speed = 0.1;
              click_method = "button_areas";
            };
          };
          session = {
            restore_windows = false;
            restore_camera = false;
          };
          cursor.inactive_opacity = 0.25;
          mouse = {
            on-canvas =
              lib.optionalAttrs (noctaliaEnabled && !desktopEnabled) {
                "right" = "spawn noctalia msg panel-toggle launcher";
              }
              // lib.optionalAttrs noctaliaEnabled {
                "middle" = "spawn noctalia msg panel-toggle launcher";
              }
              // lib.optionalAttrs desktopEnabled {
                "right" = "spawn driftwm-desktop menu";
              };
            anywhere = {
              "ctrl+alt+trackpad-scroll" = "pan-viewport";
              "ctrl+alt+left" = "pan-viewport";
            };
          };
          touch = {
            on-canvas = lib.optionalAttrs noctaliaEnabled {
              "2-finger-tap" = "spawn noctalia msg panel-toggle launcher";
            };
            anywhere = lib.optionalAttrs noctaliaEnabled {
              "4-finger-tap" = "spawn noctalia msg panel-toggle launcher";
            };
          };
          gestures = {
            swipe_threshold = 6;
            on-window = {
              "3-finger-doubletap-swipe" = "none";
              "alt+3-finger-doubletap-swipe" = "move-window";
              "ctrl+alt+3-finger-doubletap-swipe" = "resize-window";
              "ctrl+2-finger-pinch-in" = "zoom-out";
              "ctrl+2-finger-pinch-out" = "zoom-in";
            };
          };
          navigation.edge_pan = {
            zone = 60.0;
            cursor_zone = 10.0;
            speed_min = 1.0;
            speed_max = 6.0;
            cursor_pan = false;
          };
          snap = {
            enabled = true;
            gap = 8;
            distance = 20;
            centers = true;
            corners = true;
          };
          zoom = {
            trackpad_speed = 1.2;
            reset_on_new_window = false;
            reset_on_activation = false;
            fit_padding = 24.0;
          };
          background = {
            type = "shader";
            path = "~/.config/driftwm/background.glsl";
            texture = "${config.stylix.image}";
            animate_fps =
              if isSlow
              then 15
              else 24;
          };
          decorations = {
            title_bar_height = 30;
            bg_color = "#${colors.base00}";
            fg_color = "#${colors.base05}";
            corner_radius = 10;
            border_width = 2;
            border_color = "#${colors.base02}";
            border_color_focused = "#${colors.base0E}";
            shadow = true;
            font = config.stylix.fonts.monospace.name or "JetBrainsMono Nerd Font";
          };
          output.outline = {
            color = "#${colors.base0E}";
            thickness = 1;
          };
          xwayland = {
            enabled = true;
            path = "${lib.getExe pkgs.xwayland-satellite}";
          };
          keybindings = baseKeybindings // bookmarkBindings // noctaliaKeybindings // directionalBindings;
          window_rules = windowRules;
        }
        cfg.extraConfig;
    in {
      xdg.configFile."driftwm/config.toml".source =
        tomlFormat.generate "driftwm-config.toml" driftwmConfig;
      xdg.configFile."driftwm/background.glsl".source = ./_wallpaper.glsl;
      xdg.configFile."xdg-desktop-portal/driftwm-portals.conf".text = ''
        [preferred]
        default=kde
        org.freedesktop.impl.portal.ScreenCast=wlr
        org.freedesktop.impl.portal.Screenshot=wlr
      '';
      xdg.configFile."xdg-desktop-portal-wlr/config".text = ''
        [screencast]
        chooser_type=none
      '';

      home.sessionVariables = {
        QT_QPA_PLATFORM = "wayland;xcb";
        QS_ICON_THEME = "breeze-dark";
      };
    };
  };
}
