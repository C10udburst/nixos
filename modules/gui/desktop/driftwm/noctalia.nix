{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.features.gui.desktop.driftwm.noctalia;
  driftwmEnabled = config.features.gui.desktop.driftwm.enable;

  mobile = config.features.core.hardware.mobile or false;
  touchscreen = config.features.core.hardware.touchscreen or false;
  steviaEnabled = config.features.gui.desktop.driftwm.stevia;
  handwritingEnabled = config.features.gui.desktop.driftwm.handwriting or false;
  slow = config.features.core.hardware.slow or false;
  compactMode = mobile && touchscreen;
  hasDocker = config.features.compat.podman.enable or false;
  hasTailscale = config.features.services.tailscale.enable or false;
  hasOpenvpn = config.features.services.vpn.openvpn or false;
  hasNixIndex = config.features.shell.utils.nix or false;
  hasVoxtype = config.features.gui.services.voxtype.enable or false;
  hasOsk = steviaEnabled || handwritingEnabled;
  # rylos/usb-manager mounts, unlocks and safely removes media via udisksctl
  usbManagerEnabled = cfg.plugins.hardware && !slow;

  pluginMap = {
    battery-threshold = "damian-ds7/battery-threshold";
    cat = "dotnetrob/cat";
    driftwm = "cloudburst/driftwm";
    driftwm-windows = "cloudburst/driftwm-windows";
    unicode = "cloudburst/unicode";
    cloudburst-nix = "cloudburst/nix";
    crashes = "umedbazarov/crashes";
    drive-health = "gustav0ar/drive-health";
    hassio = "pozzoo/hassio";
    voxtype = "gabedunn/voxtype";
    shipyard = "ishan0121/shipyard";
    phone-connect = "icefish/phone-connect";
    procmon = "weinguyen/procmon";
    screen-toolkit = "cloudburst/screen-toolkit";
    tailscale = "davemhammer/tailscale";
    usb-manager = "rylos/usb-manager";
    vpn-manager = "andrewdems/vpn-manager";
  };

  batteryPluginNames = lib.optionals cfg.plugins.batteryThreshold ["battery-threshold"];
  containerPluginNames = lib.optionals (hasDocker && !slow && cfg.plugins.containers) ["shipyard"];
  tailscalePluginNames = lib.optionals (hasTailscale && cfg.plugins.connectivity) ["tailscale"];
  vpnPluginNames = lib.optionals (hasOpenvpn && cfg.plugins.connectivity) ["vpn-manager"];
  nixIndexPluginNames = lib.optionals hasNixIndex ["cloudburst-nix"];

  selectedPluginNames =
    lib.optionals cfg.plugins.core [
      "cat"
      "driftwm"
      "driftwm-windows"
      "unicode"
    ]
    ++ lib.optionals cfg.plugins.system [
      "screen-toolkit"
      "hassio"
    ]
    ++ lib.optionals (cfg.plugins.system && !slow) ["procmon"]
    ++ lib.optionals (!slow) ["crashes"]
    ++ lib.optionals (cfg.plugins.hardware && !slow) [
      "drive-health"
      "usb-manager"
    ]
    ++ lib.optionals (cfg.plugins.connectivity && !slow) ["phone-connect"]
    ++ batteryPluginNames
    ++ containerPluginNames
    ++ tailscalePluginNames
    ++ vpnPluginNames
    ++ nixIndexPluginNames
    ++ lib.optionals hasVoxtype ["voxtype"];

  enabledPluginIds = map (name: pluginMap.${name}) (lib.unique selectedPluginNames);

  hasScreenToolkit = lib.elem "screen-toolkit" selectedPluginNames;
in {
  options.features.gui.desktop.driftwm.noctalia = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = driftwmEnabled && true;
    };
    plugins = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };
      core = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };
      system = lib.mkOption {
        type = lib.types.bool;
        default = true;
      };
      hardware = lib.mkOption {
        type = lib.types.bool;
        default = !slow;
      };
      mobile = lib.mkOption {
        type = lib.types.bool;
        default = mobile;
      };
      batteryThreshold = lib.mkOption {
        type = lib.types.bool;
        default = mobile && cfg.plugins.mobile;
      };
      connectivity = lib.mkOption {
        type = lib.types.bool;
        default = !slow;
      };
      containers = lib.mkOption {
        type = lib.types.bool;
        default = hasDocker;
      };
    };
  };

  config = lib.mkMerge [
    {
      flake-file.inputs = {
        noctalia-community-plugins = {
          url = "github:noctalia-dev/community-plugins";
          flake = false;
        };
        noctalia-cloudburst = {
          url = "github:C10udburst/noctalia-v5";
          flake = false;
        };
      };
    }
    (lib.mkIf cfg.enable {
      home-manager.users.cloudburst = {config, ...}: let
        colors = config.lib.stylix.colors.withHashtag;
      in {
        # Stylix 26.11 grew a noctalia target that writes the same settings by hand
        # below (palette `Stylix.json`, theme, opacity, fonts), so leave it off.
        stylix.targets.noctalia.enable = false;

        home.packages = with pkgs;
          [
            ddcutil
            wl-screenrec
            tesseract
          ]
          ++ (lib.optionals hasScreenToolkit [
            imagemagick
            hyprpicker
            zbar
          ])
          ++ (lib.optionals mobile [upower])
          ++ (lib.optionals (!slow) [
            smartmontools
            kdePackages.kdeconnect-kde
            sshfs
            glib
          ]);

        xdg.configFile."noctalia/palettes/Stylix.json".text = builtins.toJSON {
          dark = {
            mPrimary = colors.base0D;
            mOnPrimary = colors.base00;
            mSecondary = colors.base0E;
            mOnSecondary = colors.base00;
            mTertiary = colors.base0C;
            mOnTertiary = colors.base00;
            mError = colors.base08;
            mOnError = colors.base00;
            mSurface = colors.base00;
            mOnSurface = colors.base05;
            mSurfaceVariant = colors.base01;
            mOnSurfaceVariant = colors.base05;
            mOutline = colors.base03;
            mShadow = colors.base00;
            mHover = colors.base02;
            mOnHover = colors.base05;

            terminal = {
              background = colors.base00;
              foreground = colors.base05;
              cursor = colors.base05;
              cursorText = colors.base00;
              selectionBg = colors.base02;
              selectionFg = colors.base05;
              normal = {
                black = colors.base00;
                red = colors.base08;
                green = colors.base0B;
                yellow = colors.base0A;
                blue = colors.base0D;
                magenta = colors.base0E;
                cyan = colors.base0C;
                white = colors.base05;
              };
              bright = {
                black = colors.base03;
                red = colors.base08;
                green = colors.base0B;
                yellow = colors.base0A;
                blue = colors.base0D;
                magenta = colors.base0E;
                cyan = colors.base0C;
                white = colors.base07;
              };
            };
          };
        };

        # Noctalia 5.6 is packaged in nixpkgs together with its home-manager module,
        # so the upstream flake input is gone.
        programs.noctalia = {
          enable = true;
          package = pkgs.noctalia;
          settings = {
            shell = {
              setup_wizard_enabled = false;
              corner_radius_scale = 2.0;
              font_family = config.stylix.fonts.monospace.name or "monospace";
              polkit_agent = true;
              password_style = "random";
              panel_anchor_bar = "main";
              screen_time_enabled = true;
              settings_window_translucent = true;
              clipboard_image_action_command = "nomacs {path}";
              animation.speed = 0.85;
              launcher = {
                app_grid = true;
                category_icons_only = true;
                layout = "simple";
                show_app_actions = true;
                providers.windows.global = true;
              };
              panel = {
                session_position = "center";
                list_item_background = true;
                transparency_mode =
                  if slow
                  then "solid"
                  else "soft";
                open_near_click_control_center = true;
                session_placement = "floating";
                floating_offset = 16;
                # With the OSK on demand, an attached launcher keeps the panel
                # compact so the keyboard doesn't fight a floating overlay.
                launcher_placement =
                  if steviaEnabled
                  then "attached"
                  else "floating";
                clipboard_placement =
                  if steviaEnabled
                  then "attached"
                  else "floating";
                control_center_placement =
                  if steviaEnabled
                  then "attached"
                  else "floating";
              };
              session.actions =
                lib.imap0
                (
                  i: action:
                    action
                    // {
                      shortcut = toString (i + 1);
                      countdown_seconds = 3;
                    }
                )
                [
                  {action = "lock";}
                  {
                    action = "logout";
                    command = "driftwm msg action quit";
                  }
                  {action = "suspend";}
                  {action = "reboot";}
                  {action = "reboot_uefi";}
                  {
                    action = "shutdown";
                    variant = "destructive";
                  }
                ];
            };

            wallpaper.enabled = false;
            weather.enabled = true;
            location.auto_locate = true;
            desktop_widgets.enabled = false;
            nightlight.enabled = true;

            theme = {
              mode = config.stylix.polarity or "dark";
              source = "custom";
              custom_palette = "Stylix";
              pure_black_dark = false;
              templates = {
                enable_builtin_templates = false;
                enable_community_templates = false;
              };
            };

            lockscreen = {
              blurred_desktop = true;
              allow_empty_password = false;
              transition = ["fade"];
            };

            dock = {
              auto_hide = false;
              reserve_space = false;
              cross_axis_padding = 4;
              main_axis_padding = 4;
              item_spacing = 4;
              background_opacity = 0.5;
              enabled = true;
              icon_size = 28;
              launcher_position = "start";
              show_dots = true;
              magnification_scale = 1.55;
              pinned = [
                "chromium-browser"
                "org.kde.dolphin"
                "org.kde.konsole"
              ];
            };

            idle = {
              behavior_order =
                if mobile
                then [
                  "lock"
                  "screen-off"
                  "suspend"
                ]
                else ["screen-off"];
              behavior = {
                screen-off.enabled = true;
                lock.enabled = mobile;
                suspend.enabled = mobile;
              };
            };

            audio = {
              enable_overdrive = true;
              enable_sounds = true;
              sound_volume = 0.75;
            };

            brightness = {
              enable_ddcutil = true;
              sync_all_monitors = true;
              minimum_brightness = 0.01;
            };

            calendar = {
              enabled = true;
              account.polish_holiday = {
                name = "Święta w Polsce";
                server_url = "https://calendar.google.com/calendar/ical/pl.polish%23holiday%40group.v.calendar.google.com/public/basic.ics";
                type = "ics";
              };
            };

            control_center = {
              sidebar = "full";
              calendar.show_week_numbers = true;
              shortcuts = [
                {type = "wifi";}
                {type = "bluetooth";}
                {type = "caffeine";}
                {type = "nightlight";}
                {type = "mic_mute";}
                {type = "notification";}
              ];
            };

            bar = {
              order = ["main"];
              main = {
                position = "bottom";
                radius = 24;
                background_opacity = 0.65;
                margin_ends =
                  if compactMode
                  then 10
                  else 100;
                reserve_space = true;
                thickness = 36;
                scale =
                  if compactMode
                  then 1.5
                  else 1.0;
                compact = compactMode;

                # dead-zone right click opens the control center by default
                dead_zone.actions.right = "none";

                # the left cluster sits between the cpu cat (sysmon_group) and the
                # home assistant status: osk, lock keys, then the dictation button
                start =
                  if compactMode
                  then
                    [
                      "launcher"
                      "clock"
                    ]
                    ++ lib.optionals (!slow) ["procmon_widget"]
                    ++ lib.optionals hasOsk ["group:osk_group"]
                    ++ [
                      "lock_keys"
                    ]
                    ++ lib.optionals hasVoxtype ["voxtype_status"]
                    ++ [
                      "hassio_status"
                    ]
                  else
                    [
                      "launcher"
                      "clock"
                      "weather"
                    ]
                    ++ lib.optionals (!slow) ["group:sysmon_group"]
                    ++ [
                      "group:media_group"
                    ]
                    ++ lib.optionals hasOsk ["group:osk_group"]
                    ++ [
                      "lock_keys"
                    ]
                    ++ lib.optionals hasVoxtype ["voxtype_status"]
                    ++ [
                      "hassio_status"
                    ];

                center =
                  if compactMode
                  then [
                    "driftwm"
                    "screen_toolkit"
                    "session"
                    "clipboard"
                    "group:notifications_group"
                  ]
                  else [
                    "group:window_session"
                    "clipboard"
                    "group:notifications_group"
                  ];

                end =
                  lib.optionals (!compactMode) ["group:storage_privacy"]
                  ++ lib.optionals mobile ["group:battery_group"]
                  ++ [
                    "group:network_group"
                    "group:system_controls"
                    "tray"
                    "control-center"
                  ];

                capsule_group =
                  [
                    {
                      id = "system_controls";
                      accordion = false;
                      accordion_direction = "end";
                      enabled = true;
                      members = [
                        "brightness"
                        "volume"
                        "bluetooth"
                      ];
                    }
                    {
                      id = "network_group";
                      accordion = true;
                      accordion_direction = "end";
                      enabled = true;
                      members =
                        [
                          "network"
                        ]
                        ++ (lib.optionals hasTailscale ["tailscale_status"])
                        ++ (lib.optionals hasOpenvpn ["vpn_manager"]);
                    }
                    {
                      id = "storage_privacy";
                      accordion = true;
                      accordion_direction = "end";
                      enabled = true;
                      members =
                        [
                          "privacy"
                        ]
                        ++ (lib.optionals (!slow) [
                          "usb_manager"
                          "drive_summary"
                        ]);
                    }
                    {
                      id = "window_session";
                      accordion = true;
                      accordion_direction = "end";
                      enabled = true;
                      members = ["driftwm"] ++ (lib.optionals (!slow) ["screen_toolkit"]) ++ ["session"];
                    }
                    {
                      id = "media_group";
                      accordion = true;
                      accordion_direction = "end";
                      enabled = true;
                      members = (lib.optionals (!slow) ["audio_visualizer"]) ++ ["media"];
                    }
                    {
                      id = "notifications_group";
                      accordion = true;
                      accordion_direction = "start";
                      enabled = true;
                      members = ["notifications"] ++ (lib.optionals (!slow) ["phone_bar"]);
                    }
                    {
                      id = "sysmon_group";
                      accordion = true;
                      accordion_direction = "end";
                      enabled = !slow;
                      members =
                        [
                          "cat_widget"
                        ]
                        ++ (lib.optionals (!slow) [
                          "procmon_widget"
                          "crashes_button"
                        ])
                        ++ lib.optionals (hasDocker && !slow) ["shipyard"];
                    }
                  ]
                  ++ lib.optionals (steviaEnabled || handwritingEnabled) [
                    {
                      id = "osk_group";
                      accordion = true;
                      accordion_direction = "end";
                      enabled = true;
                      members =
                        (lib.optionals steviaEnabled ["osk_toggle"])
                        ++ (lib.optionals handwritingEnabled ["handwriting_toggle"]);
                    }
                  ]
                  ++ lib.optionals (mobile || cfg.plugins.batteryThreshold) [
                    {
                      id = "battery_group";
                      accordion = true;
                      accordion_direction = "end";
                      enabled = true;
                      members =
                        (lib.optionals mobile ["battery"])
                        ++ (lib.optionals cfg.plugins.batteryThreshold ["battery-threshold"]);
                    }
                  ];
              };
            };

            notification.history_retention_hours = 64;

            plugins = {
              enabled = enabledPluginIds;
              source = [
                {
                  name = "community";
                  kind = "path";
                  location = "${inputs.noctalia-community-plugins}";
                }
                {
                  name = "cloudburst";
                  kind = "path";
                  location = "${inputs.noctalia-cloudburst}";
                }
              ];
            };

            plugin_settings = with pluginMap; {
              "${screen-toolkit}" = {
                panel_placement = "attached";
                result_placement = "attached";
                selected-ocr-lang = "eng+pl"; # Dont use cammelCase here
              };
              "${usb-manager}".file_manager = "dolphin";
              "${drive-health}".drives_placement = "attached";
              "${phone-connect}".panel_placement = "floating";
              "${hassio}" = {
                entity_manager_open_near_click = true;
                entity_manager_placement = "attached";
              };
              "${procmon}".panel_placement = "attached";
              "${crashes}" = {
                agent_cmd = "omp --";
                terminal_cmd = "konsole --workdir /home/cloudburst/nixos -e";
              };
              "${battery-threshold}".panel_placement = "attached";
              "${shipyard}" = {
                manager_placement = "attached";
                compose_scan_dirs = ["~/Dokumenty" "~/Projekty"];
                daemon_type = "podman";
              };
              "${tailscale}".manager_placement = "attached";
              "${vpn-manager}".panel_placement = "attached";
              "${voxtype}".osd_enabled = true;
            };

            widget = with pluginMap;
              {
                audio_visualizer.mirrored = false;
                clock = {
                  format =
                    if compactMode
                    then "{:%H:%M:%S %d.%m}"
                    else "{:%H:%M:%S %a, %d.%m}";
                  vertical_format = "{:%H:%M}";
                };
                network = {
                  show_label = !compactMode;
                  actions = {
                    middle = "exec nm-connection-editor";
                  };
                };
                driftwm.type = "${driftwm}:widget";
                lock_keys = {
                  hide_when_off = true;
                  show_scroll_lock = true;
                };
                media = {
                  hide_when_no_media = true;
                  title_scroll = "on_hover";
                };
                weather.show_condition = false;

                phone_bar.type = "${phone-connect}:bar";
                cat_widget = {
                  show_cpu_percent = true;
                  type = "${cat}:cat";
                  actions = {
                    middle = "exec plasma-systemmonitor";
                    right = "panel-toggle control-center system";
                  };
                };
                usb_manager.type = "${usb-manager}:bar";
                hassio_status.type = "${hassio}:status";
                voxtype_status.type = "${voxtype}:status";
                drive_summary.type = "${drive-health}:summary";
                screen_toolkit.type = "${screen-toolkit}:widget";
                procmon_widget.type = "${procmon}:widget";
                crashes_button = {
                  type = "custom_button";
                  glyph = "bug";
                  tooltip = "Crashes";
                  actions.left = "panel-toggle ${crashes}:panel";
                };
              }
              // lib.optionalAttrs mobile {
                battery.display_mode = "graphic";
              }
              // lib.optionalAttrs cfg.plugins.batteryThreshold {
                battery-threshold.type = "${battery-threshold}:battery-threshold";
              }
              // lib.optionalAttrs hasDocker {
                shipyard.type = "${shipyard}:shipyard";
              }
              // lib.optionalAttrs hasTailscale {
                tailscale_status.type = "${tailscale}:status";
              }
              // lib.optionalAttrs hasOpenvpn {
                vpn_manager.type = "${vpn-manager}:bar";
              }
              // lib.optionalAttrs steviaEnabled {
                osk_toggle = {
                  type = "custom_button";
                  glyph = "keyboard";
                  tooltip = "On-Screen Keyboard";
                  actions = {
                    left = "exec osk-toggle";
                  };
                };
              }
              // lib.optionalAttrs handwritingEnabled {
                handwriting_toggle = {
                  type = "custom_button";
                  glyph = "writing";
                  tooltip = "Handwriting Input";
                  actions = {
                    left = "exec handwriting-input /home/cloudburst/.config/handwriting-input/config.toml";
                  };
                };
              };
          };
        };
      };
    })
    (lib.mkIf (cfg.enable && usbManagerEnabled) {
      services.udisks2.enable = true;
    })
    (lib.mkIf (cfg.enable && cfg.plugins.batteryThreshold) {
      users.groups.battery_ctl = {};
      users.users.cloudburst.extraGroups = ["battery_ctl"];

      services.udev.extraRules = ''
        SUBSYSTEM=="power_supply", KERNEL=="BAT*", TEST=="charge_control_end_threshold", \
          RUN+="${pkgs.coreutils}/bin/chgrp battery_ctl /sys$devpath/charge_control_end_threshold", \
          RUN+="${pkgs.coreutils}/bin/chmod g+w /sys$devpath/charge_control_end_threshold"
      '';
    })
  ];
}
