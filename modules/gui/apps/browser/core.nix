{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.gui.apps.browser;
  isSlow = config.features.core.hardware.slow or false;
  extKeys = import ./_extension-keys.nix;

  # Chromium feature flags seeded into Local State (see BROWSER.md).
  labsExperiments =
    [
      "desktop-glow-up@1"
      "disable-search-engine-collection"
      "enable-incognito-themes"
      "enable-parallel-downloading@1"
      "extension-mime-request-handling@2"
      "extensions-menu-access-control@1"
      "fingerprinting-canvas-image-data-noise"
      "fingerprinting-canvas-measuretext-noise"
      "fingerprinting-client-rects-noise"
      "force-punycode-hostnames"
      "increase-incognito-storage-quota@1"
      "middle-click-autoscroll@1"
      "minimal-referrers@1"
      "no-default-browser-check"
      "no-pings"
      "reduced-system-info@1"
      "remove-client-hints@1"
      "show-avatar-button@2"
      "smooth-scrolling@1"
      "spoof-webgl-info@1"
      "webrtc-ip-handling-policy@3"
    ]
    # Low-end device mode is a labs experiment, not a CLI flag.
    ++ lib.optionals isSlow ["enable-low-end-device-mode"];
  effectiveLabs = labsExperiments ++ cfg.extraFlags;

  # Default profile preferences seeded on first run (see BROWSER.md).
  prefsSeed = {
    # Home button target (show_home_button is enabled below).
    homepage = "https://home.brix0.wilkins.pl.eu.org/";
    homepage_is_newtabpage = false;
    browser = {
      ctrl_tab_mru = true;
      custom_chrome_frame = false;
      show_forward_button = true;
      show_home_button = true;
    };
    accessibility.captions = {
      headless_caption_enabled = false;
      live_caption_enabled = true;
      live_caption_language = "pl-PL";
    };
    download = {
      default_directory = "/home/cloudburst/Pobrane/";
      prompt_for_download = false;
    };
    enable_do_not_track = true;
    toolbar.pinned_actions = [
      "kActionShowChromeLabs"
      "kActionDevTools"
    ];
    translate.enabled = true;
    vertical_tabs = {
      collapsed_state = true;
      enabled = true;
      enabled_first_time = true;
      uncollapsed_width = 240;
    };
  };

  featureFlags = [
    "VaapiVideoDecoder"
    "VaapiVideoEncoder"
    "VaapiVideoDecodeLinuxGL"
    "WebRtcPipeWireCamera"
  ];
in {
  config = lib.mkMerge [
    {
      flake-file.inputs = {
        webicons = {
          url = "github:C10udburst/webicons-nix";
          inputs.nixpkgs.follows = "nixpkgs";
        };
      };
    }
    (lib.mkIf cfg.enable {
      # Google as the default search engine. Policy keys (verified against
      # the Chromium 159 build's policy strings) are stable across updates,
      # unlike seeding the internal Preferences schema.
      environment.etc."chromium/policies/managed/GroupPolicy.json".text = builtins.toJSON {
        DefaultSearchProviderEnabled = true;
        DefaultSearchProviderName = "Google";
        DefaultSearchProviderKeyword = "google";
        DefaultSearchProviderSearchURL = "https://www.google.com/search?q={searchTerms}";
        DefaultSearchProviderSuggestURL = "https://www.google.com/complete/search?client=chrome&q={searchTerms}";
      };

      home-manager.users.cloudburst = {
        programs.chromium = {
          enable = true;
          package = pkgs.ungoogled-chromium.override {
            enableWideVine = true;
          };
          commandLineArgs =
            [
              "--allow-insecure-localhost"
              "--ozone-platform=wayland"
              "--enable-features=${lib.concatStringsSep "," featureFlags}"
              "--use-angle=gl"
              "--enable-gpu-rasterization"
              "--ignore-gpu-blocklist"
              "--disable-features=AutofillServerCommunication,AutofillEnableAccountWalletStorage,PasswordManagerOnboarding"
            ]
            ++ lib.optionals isSlow ["--enable-zero-copy"]
            ++ cfg.extraCliFlags;
        };

        # Seed Local State labs + Default/Preferences declaratively
        systemd.user.services.chromium-state = {
          Unit.Description = "Set Chromium flags and preferences declaratively";
          Install.WantedBy = ["default.target"];
          Service = {
            Type = "oneshot";
            ExecStart = pkgs.writeShellScript "set-chromium-state" ''
              set -euo pipefail
              CONFIG_DIR="$HOME/.config/chromium"
              mkdir -p "$CONFIG_DIR/Default"

              LOCAL_STATE="$CONFIG_DIR/Local State"
              [ -f "$LOCAL_STATE" ] || echo "{}" > "$LOCAL_STATE"
              ${pkgs.jq}/bin/jq \
                --argjson labs '${builtins.toJSON effectiveLabs}' \
                'del(.enabled_labs_experiments, .first_run_finished, .hovercard)
                 | .browser.enabled_labs_experiments = $labs
                 | .browser.first_run_finished = true
                 | .browser.hovercard.memory_usage_enabled = true
                 | .browser.hovercard.memory_usage_disable_migration_complete = true' \
                "$LOCAL_STATE" > "$LOCAL_STATE.tmp" && mv "$LOCAL_STATE.tmp" "$LOCAL_STATE"

              PREFS="$CONFIG_DIR/Default/Preferences"
              PINNED='${builtins.toJSON (map (n: extKeys.${n}.id) extKeys.pinned)}'
              EXISTING='{}'
              [ -f "$PREFS" ] && EXISTING=$(cat "$PREFS")
              # pinned extension IDs are enforced on every run.
              ${pkgs.jq}/bin/jq -n \
                --argjson seed '${builtins.toJSON prefsSeed}' \
                --argjson pinned "$PINNED" \
                --argjson existing "$EXISTING" \
                '($seed * $existing) * {extensions: {pinned_extensions: $pinned}}' \
                > "$PREFS.tmp" && mv "$PREFS.tmp" "$PREFS"
            '';
          };
        };

        xdg.mimeApps.defaultApplications = {
          "text/html" = ["chromium-browser.desktop"];
          "text/xml" = ["chromium-browser.desktop"];
          "application/xhtml+xml" = ["chromium-browser.desktop"];
          "application/x-mimearchive" = ["chromium-browser.desktop"];
          "x-scheme-handler/http" = ["chromium-browser.desktop"];
          "x-scheme-handler/https" = ["chromium-browser.desktop"];
          "x-scheme-handler/about" = ["chromium-browser.desktop"];
          "x-scheme-handler/unknown" = ["chromium-browser.desktop"];
          "x-scheme-handler/mailto" = ["chromium-browser.desktop"];
        };
      };
    })
  ];
}
