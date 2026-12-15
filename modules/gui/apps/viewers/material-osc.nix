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
  inherit (helpers) render cleanColors associatePackage;

  system = pkgs.stdenv.hostPlatform.system;

  # mpv carrying the material-osc OSC and thumbfast, straight from the flake
  mpvPackage = inputs.material-osc.packages.${system}.mpv;

  # material-osc theme, generated from the Stylix palette
  materialOscConf = render "material-osc.conf" ./_material-osc.conf.j2 {
    accent = cleanColors.base0D;
  };

  # mpv has no window of its own when started without a file, so an app-grid
  # launch opens a KDE file picker and plays whatever comes back.
  materialOsc = pkgs.writeShellScriptBin "mpv" ''
    if [ "$#" -eq 0 ]; then
      file=$(${pkgs.kdePackages.kdialog}/bin/kdialog --getopenfilename "$HOME" \
        "Videos & Audio (*.mp4 *.mkv *.webm *.avi *.mov *.m4v *.flv *.wmv *.mpg *.mpeg *.ts *.3gp;Video);;Audio (*.mp3 *.flac *.ogg *.opus *.m4a *.wav *.aac *.wma *.ape;Audio);;All files (*)")
      [ -z "$file" ] && exit 0
      exec ${lib.getExe mpvPackage} "$file"
    else
      exec ${lib.getExe mpvPackage} "$@"
    fi
  '';

  desktopEntry = pkgs.makeDesktopItem {
    name = "material-osc";
    desktopName = "Material OSC";
    genericName = "Media Player";
    comment = "mpv with the Material OSC interface";
    exec = "mpv %U";
    # mpvPackage is not a top-level systemPackage (the wrapper owns bin/mpv),
    # so point the icon at its bundled svg instead of relying on the icon theme.
    icon = "${mpvPackage}/share/icons/hicolor/scalable/apps/mpv.svg";
    categories = [
      "AudioVideo"
      "Audio"
      "Video"
      "Player"
    ];
  };

  # default every video/audio MIME type mpv handles to the wrapper's desktop entry
  mimeDefaults = lib.mapAttrs' (
    mime: _: lib.nameValuePair mime ["material-osc.desktop"]
  ) (
    lib.filterAttrs (
      mime: _: lib.hasPrefix "video/" mime || lib.hasPrefix "audio/" mime
    ) (associatePackage mpvPackage)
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
      # the wrapper owns bin/mpv; mpvPackage stays a dependency (icon, MIME
      # scan, the wrapper's exec target) but is not linked separately
      environment.systemPackages = [
        materialOsc
        desktopEntry
      ];

      home-manager.users.cloudburst = {
        xdg.configFile."mpv/script-opts/material-osc.conf".source = materialOscConf;
        xdg.mimeApps.defaultApplications = mimeDefaults;
      };
    })
  ];
}
