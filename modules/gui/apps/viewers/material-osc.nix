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

  # mpv has no MIDI demuxer (and no pipe: stream protocol), so MIDI files are
  # rendered to a temporary WAV with fluidsynth and re-opened by mpv through the
  # stream-open-filename property (see the on_load hook in ./_midi.lua)
  midiLua = pkgs.replaceVars ./_midi.lua {
    soundfont = "${pkgs.soundfont-fluid}/share/soundfonts/FluidR3_GM2-2.sf2";
    fluidsynth = "${pkgs.fluidsynth}/bin/fluidsynth";
  };
  # buildLua installs a script under its source file's basename; stage the script
  # as a clean "midi.lua" rather than replaceVars' hash-prefixed store name
  midiSrc = pkgs.runCommand "mpv-midi-src" { } ''
    mkdir -p $out
    cp ${midiLua} $out/midi.lua
  '';
  mpvMidi = pkgs.mpvScripts.buildLua {
    pname = "mpv-midi";
    version = "0.1.0";
    dontUnpack = true;
    scriptPath = "${midiSrc}/midi.lua";
  };

  # mpv carrying the material-osc OSC, thumbfast, torrent streaming (webtorrent),
  # MPRIS media-key support, undo/redo for accidental seeks and an audio
  # visualizer; everything but material-osc comes from nixpkgs mpvScripts
  mpvWithScripts = pkgs.mpv.override {
    scripts = [
      inputs.material-osc.packages.${system}.default
      pkgs.mpvScripts.thumbfast
      pkgs.mpvScripts.webtorrent-mpv-hook
      pkgs.mpvScripts.mpris
      pkgs.mpvScripts.eisa01.undoredo
      pkgs.mpvScripts.visualizer
      mpvMidi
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
        # mpv's own desktop file doesn't advertise audio/midi, so wire .mid/.midi/.kar
        # to material-osc explicitly (the mpv-midi script renders them via fluidsynth)
        xdg.mimeApps.defaultApplications =
          mimeDefaults
          // { "audio/midi" = [ "material-osc.desktop" ]; };
      };
    })
  ];
}
