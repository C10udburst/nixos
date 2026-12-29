{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  cfg = config.features.gui.apps.browser;
  extCfg = cfg.extensions;
  isSlow = config.features.core.hardware.slow or false;
  mkExtension = import ./_mkextension.nix {inherit lib pkgs;};
  extKeys = import ./_extension-keys.nix;

  # Dependency-tree hashes kept in files so `./npmdeps` can refresh them
  # without touching module code on flake updates.
  npmHash = name: builtins.readFile ./_hashes/${name};

  # Only the extension/ subproject is relevant; it carries its own lockfile.
  thingportSrc = pkgs.runCommand "thingport-extension-src" {} ''
    cp -R ${inputs.extension-thingport}/extension $out
    chmod -R u+w $out
  '';

  extensions = {
    uBlock = mkExtension {
      pname = "ublock-origin";
      src = inputs.extension-ublock;
      versionFile = "dist/version";
      pkgManager = null;
      outDir = "dist/build/uBlock0.chromium";
      extensionKey = extKeys.uBlock.key;
      nativeBuildInputs = [
        pkgs.python3
        pkgs.bash
      ];
      buildPhase = ''
        runHook preBuild
        export HOME=$TMPDIR
        # uBlock bundles third-party filter lists from the uAssets repos;
        # provide them from flake inputs instead of cloning at build time.
        # (make-chromium.sh is run via bash because its /usr/bin/env
        # shebang does not exist inside the build sandbox.)
        mkdir -p dist/build/uAssets
        ln -s ${inputs.extension-uassets} dist/build/uAssets/main
        ln -s ${inputs.extension-uassets-prod} dist/build/uAssets/prod
        bash tools/make-chromium.sh
        runHook postBuild
      '';
    };

    violentmonkey = mkExtension {
      pname = "violentmonkey";
      src = inputs.extension-violentmonkey;
      pkgManager = "pnpm";
      depsHash = npmHash "violentmonkey";
      buildScript = "build";
      outDir = "dist";
      extensionKey = extKeys.violentmonkey.key;
      # Resilient to upstream churn: plain --replace, not --replace-fail.
      postPatch = ''
        substituteInPlace package.json \
          --replace '"preinstall": "npx only-allow pnpm",' "" \
          --replace '"prepare": "husky",' ""
      '';
    };

    # Lightweight Bitwarden replacement: plain-JS extension, no build
    # step, and it pins its own extension ID via a key in the manifest.
    bwLite = mkExtension {
      pname = "bw-lite";
      src = inputs.extension-bw-lite;
      versionFile = "manifest.json";
      pkgManager = null;
      buildPhase = "true";
      outDir = ".";
    };

    sponsorblock = mkExtension {
      pname = "sponsorblock";
      extensionKey = extKeys.sponsorblock.key;
      src = inputs.extension-sponsorblock;
      depsHash = npmHash "sponsorblock";
      buildPhase = ''
        runHook preBuild
        # Upstream ships config.json.example; the build reads config.json.
        cp config.json.example config.json
        # git submodules are absent from the flake source.
        rm -rf maze-utils public/_locales
        cp -R ${inputs.extension-maze-utils} maze-utils
        cp -R ${inputs.extension-locales} public/_locales
        npm run build
        runHook postBuild
      '';
      outDir = "dist";
      # Upstream lockfiles sometimes lack `resolved` URLs, which
      # prefetch-npm-deps cannot cache; normalize them at build time.
      # Install scripts phone home (chrome-for-testing), so skip them.
      npmInstallFlags = ["--ignore-scripts"];
      postPatch = ''
        ${pkgs.jq}/bin/jq -f ${./_locks/fix-resolved.jq} package-lock.json \
          > package-lock.json.tmp \
          && mv package-lock.json.tmp package-lock.json
      '';
    };

    deArrow = mkExtension {
      pname = "dearrow";
      extensionKey = extKeys.deArrow.key;
      src = inputs.extension-dearrow;
      depsHash = npmHash "dearrow";
      buildPhase = ''
        runHook preBuild
        cp config.json.example config.json
        # git submodules are absent from the flake source; _locales comes
        # from the ExtensionTranslations submodule (crowdin-managed).
        rm -rf maze-utils public/_locales
        cp -R ${inputs.extension-maze-utils} maze-utils
        cp -R ${inputs.extension-locales} public/_locales
        npm run build
        runHook postBuild
      '';
      outDir = "dist";
      npmInstallFlags = ["--ignore-scripts"];
      postPatch = ''
        ${pkgs.jq}/bin/jq -f ${./_locks/fix-resolved.jq} package-lock.json \
          > package-lock.json.tmp \
          && mv package-lock.json.tmp package-lock.json
      '';
    };

    thingport = mkExtension {
      pname = "thingport";
      extensionKey = extKeys.thingport.key;
      src = thingportSrc;
      versionFrom = inputs.extension-thingport;
      versionFile = "extension/package.json";
      depsHash = npmHash "thingport";
      buildScript = "build:chrome";
      outDir = "dist/chrome";
    };

    fastforward = mkExtension {
      pname = "fastforward";
      extensionKey = extKeys.fastforward.key;
      src = inputs.extension-fastforward;
      depsHash = npmHash "fastforward";
      # `nover` mode versions via `git rev-list --count HEAD`, which is
      # undefined for flake sources (no .git) → invalid "0.undefined"
      # manifest. Use `ver` mode and derive version.txt from the source's
      # own platform manifest instead.
      postPatch = ''
        ${pkgs.jq}/bin/jq -r '.version' platform_spec/chromium/manifest.json > version.txt
      '';
      buildPhase = ''
        runHook preBuild
        export HOME=$TMPDIR
        npm run build -- chromium ver
        runHook postBuild
      '';
      outDir = "build/FastForward.chromium";
    };

    consentOmatic = mkExtension {
      pname = "consent-o-matic";
      extensionKey = extKeys.consentOmatic.key;
      src = inputs.extension-consent-o-matic;
      depsHash = npmHash "consent-o-matic";
      buildScript = "build-chromium";
      outDir = "build";
    };

    opfsExplorer = mkExtension {
      pname = "opfs-explorer";
      extensionKey = extKeys.opfsExplorer.key;
      src = inputs.extension-opfs-explorer;
      depsHash = npmHash "opfs-explorer";
      buildScript = "build";
      outDir = "dist";
    };

    refinedGithub = mkExtension {
      pname = "refined-github";
      extensionKey = extKeys.refinedGithub.key;
      src = inputs.extension-refined-github;
      depsHash = npmHash "refined-github";
      buildScript = "build";
      outDir = "distribution";
    };
  };

  enabledExtensions = lib.filterAttrs (name: _dr: extCfg.${name}) extensions;
in {
  options.features.gui.apps.browser.extensions = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = cfg.enable && true;
    };
    # Pinned to the toolbar: always part of the bundle.
    uBlock = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && true;
    };
    violentmonkey = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && true;
    };
    bwLite = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && true;
    };
    # Not pinned: bundled, but opt-out on slow hardware where requested.
    sponsorblock = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && true;
    };
    deArrow = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && true;
    };
    fastforward = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && !isSlow;
    };
    thingport = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && !isSlow;
    };
    consentOmatic = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && !isSlow;
    };
    opfsExplorer = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && !isSlow;
    };
    refinedGithub = lib.mkOption {
      type = lib.types.bool;
      default = extCfg.enable && !isSlow;
    };
  };

  # Internal hook so the extensions can be built/inspected on their own
  # (nix eval .#nixosConfigurations.<host>.config.features...extensionPackages).
  options.features.gui.apps.browser.extensionPackages = lib.mkOption {
    type = lib.types.attrsOf lib.types.package;
    default = extensions;
    internal = true;
  };

  config = lib.mkMerge [
    {
      flake-file.inputs = {
        extension-ublock = {
          url = "github:gorhill/ublock";
          flake = false;
        };
        extension-uassets = {
          url = "github:uBlockOrigin/uAssets";
          flake = false;
        };
        extension-uassets-prod = {
          url = "github:uBlockOrigin/uAssets/gh-pages";
          flake = false;
        };
        extension-violentmonkey = {
          url = "github:violentmonkey/violentmonkey";
          flake = false;
        };
        extension-bw-lite = {
          url = "github:yowmamasita/bw-lite";
          flake = false;
        };
        extension-maze-utils = {
          url = "github:ajayyy/maze-utils";
          flake = false;
        };
        extension-locales = {
          url = "github:ajayyy/ExtensionTranslations";
          flake = false;
        };
        extension-sponsorblock = {
          url = "github:ajayyy/SponsorBlock";
          flake = false;
        };
        extension-dearrow = {
          url = "github:ajayyy/DeArrow";
          flake = false;
        };
        extension-thingport = {
          url = "github:Thingport/Thingport";
          flake = false;
        };
        extension-fastforward = {
          url = "github:fastforwardteam/fastforward";
          flake = false;
        };
        extension-consent-o-matic = {
          url = "github:cavi-au/consent-o-matic";
          flake = false;
        };
        extension-opfs-explorer = {
          url = "github:hasanbayatme/opfs-explorer";
          flake = false;
        };
        extension-refined-github = {
          url = "github:refined-github/refined-github";
          flake = false;
        };
      };
    }

    (lib.mkIf extCfg.enable {
      # Keep the extension derivations reachable from the user profile
      # (the --load-extension string alone creates no dependency edge).
      home-manager.users.cloudburst.home.packages =
        lib.attrValues enabledExtensions;

      # Chromium keeps only the last occurrence of a repeated switch, so
      # the Stylix browser theme (gui.theme.chromium) rides along in this
      # single --load-extension flag.
      home-manager.users.cloudburst.programs.chromium.commandLineArgs = let
        themePkg = config.features.gui.apps.browser.theme.package;
      in
        lib.mkAfter [
          "--load-extension=${
            lib.concatStringsSep ","
            (lib.mapAttrsToList (_: pkg: "${pkg}/${pkg.pname}") enabledExtensions
              ++ lib.optional (themePkg != null) themePkg)
          }"
        ];
    })
  ];
}
