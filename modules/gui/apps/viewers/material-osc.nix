{
  config,
  lib,
  pkgs,
  inputs,
  helpers ? null,
  ...
}: let
  cfg = config.features.gui.apps.viewers.material-osc;
  viewersEnabled = config.features.gui.apps.viewers.enable;
  inherit (helpers) cleanColors associatePackage;

  system = pkgs.stdenv.hostPlatform.system;

  # mpv carrying the material-osc OSC, thumbfast, torrent streaming (webtorrent),
  # MPRIS media-key support and undo/redo for accidental seeks; everything but
  # material-osc comes from nixpkgs mpvScripts
  mpvWithScripts = pkgs.mpv.override {
    scripts = [
      inputs.material-osc.packages.${system}.default
      pkgs.mpvScripts.thumbfast
      pkgs.mpvScripts.webtorrent-mpv-hook
      pkgs.mpvScripts.mpris
      pkgs.mpvScripts.eisa01.undoredo
    ];
  };

  # mpv ships its own mpv.desktop / umpv.desktop launcher entries; strip them
  # so app launchers only show the material-osc entry below
  mpvPackage = pkgs.symlinkJoin {
    name = "mpv-material-osc";
    paths = [ mpvWithScripts ];
    postBuild = "rm -rf $out/share/applications";
  };

  desktopEntry = pkgs.makeDesktopItem {
    name = "material-osc";
    desktopName = "Material OSC";
    genericName = "Media Player";
    comment = "mpv with the Material OSC interface";
    exec = "mpv %U";
    icon = "mpv";
    # mpv windows carry WM_CLASS "mpv", so associate them with this entry
    startupWMClass = "mpv";
    categories = [
      "AudioVideo"
      "Audio"
      "Video"
      "Player"
    ];
  };

  # default every video/audio MIME type mpv handles to the material-osc desktop entry
  mimeDefaults =
    lib.mapAttrs' (
      mime: _: lib.nameValuePair mime ["material-osc.desktop"]
    ) (
      lib.filterAttrs (
        mime: _: lib.hasPrefix "video/" mime || lib.hasPrefix "audio/" mime
      ) (associatePackage mpvWithScripts)
    );
in {
  options.features.gui.apps.viewers.material-osc = lib.mkOption {
    type = lib.types.bool;
    default = viewersEnabled && true;
  };

  config = lib.mkMerge [
    {
      flake-file.inputs.material-osc = {
        url = "github:brahmkshatriya/material-osc";
        inputs.nixpkgs.follows = "nixpkgs";
      };
    }
    (lib.mkIf cfg {
      environment.systemPackages = [
        mpvPackage
        desktopEntry
      ];

      home-manager.users.cloudburst = {
        # idle=yes keeps mpv open when launched without a file; border=no makes
        # the window borderless so material-osc draws its own window controls
        xdg.configFile."mpv/mpv.conf".text = ''
          idle=yes
          border=no
        '';
        # material-osc theme: accent_color is its only themeable knob (background
        # and surfaces are hardcoded upstream); material-osc strips the quotes
        xdg.configFile."mpv/script-opts/material-osc.conf".text = ''
          accent_color = "#${cleanColors.base0B}"
        '';
        # thumbfast: also build thumbnails for network streams
        xdg.configFile."mpv/script-opts/thumbfast.conf".text = "network=yes\n";
        xdg.mimeApps.defaultApplications = mimeDefaults;
      };
    })
  ];
}
