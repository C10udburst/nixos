{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.compat.appimage;

  # Executed *inside* the FHS environment. Receives the host-side mount
  # directory, the resolved entry point and the original AppImage path; the
  # remaining arguments are passed to the app.
  appimageInner = pkgs.writeShellScriptBin "appimage-inner" ''
    set -euo pipefail
    mountdir="$1"
    entry="$2"
    appimage="$3"
    shift 3

    export APPIMAGE="$appimage"
    export APPIMAGE_SILENT_INSTALL=1
    # Skip AppImageLauncher desktop-integration: run the app without adding
    # itself to the applications list / desktop file database.
    export APPIMAGELAUNCHER_DISABLE=1
    # avoid AppImages picking up mismatched Qt plugins from the host
    unset QT_PLUGIN_PATH

    exec "$entry" "$@"
  '';

  # FHS runtime: upstream's appimage baseline (Steam-chroot derived) plus the
  # libraries the target AppImages need on top of it (verified with ldd):
  #  - OrcaSlicer:   webkit2gtk-4.1 + libsoup-3, gstreamer, mspack, webp
  #  - ytminamp:     gnutls stack (nettle/tasn1/idn2/unistring)
  #  - Echo:         libcrypt.so.1 (nixpkgs main only ships .so.2)
  #  - dust3d:       libpng for the Qt xcb platform plugin
  #  - Luanti:       libzstd/libopenal/libsqlite3 — still won't run: it
  #                  needs Ubuntu's libcurl-gnutls.so.4 with CURL_GNUTLS_3
  #                  symbol versioning, which nixpkgs' curl lacks
  #  - LearnHarness: GTK3/nss/alsa/udev (covered by the upstream baseline)
  appimageEnv = pkgs.buildFHSEnv (
    lib.recursiveUpdate pkgs.appimageTools.defaultFhsEnvArgs {
      pname = "appimage";
      version = "1";

      targetPkgs = p:
        [appimageInner]
        ++ pkgs.appimageTools.defaultFhsEnvArgs.targetPkgs p
        ++ (with p; [
          webkitgtk_4_1 # libwebkit2gtk-4.1 / libjavascriptcoregtk-4.1
          libsoup_3
          gnutls
          libidn2
          libunistring
          libmspack
          libwebp
          libpng # Qt xcb platform plugin (dust3d)
          libxcrypt-legacy # libcrypt.so.1 (Echo)
          zstd # libzstd.so.1 (Luanti)
          openal # libopenal.so.1 (Luanti)
          sqlite # libsqlite3.so.0 (Luanti)
          gst_all_1.gst-plugins-good
        ]);

      runScript = lib.getExe appimageInner;

      # Some libraries ship under a soname whose file's real SONAME differs
      # (e.g. nixpkgs' libcurl-gnutls.so.4 aliasing libcurl.so.4), so they
      # never land in the ld.so cache under that name. Expose the lib dirs
      # for direct filename resolution.
      profile = ''
        export LD_LIBRARY_PATH="/usr/lib64:/usr/lib:''${LD_LIBRARY_PATH:-}"
      '';

      meta.mainProgram = "appimage";
    }
  );

  # Host-side launcher (also the binfmt_misc interpreter): validates the
  # AppImage, mounts its squashfs payload read-only with squashfuse — no
  # extraction — and hands it to the FHS environment.
  appimage = pkgs.writeShellScriptBin "appimage" ''
    set -euo pipefail
    prog="''${0##*/}"

    # readelf (payload offset), squashfuse (mounting), fusermount3 (unmounting),
    # fuser (busy check for orphaned mounts)
    export PATH="${
      lib.makeBinPath (with pkgs; [
        binutils
        squashfuse
        fuse3
        psmisc
      ])
    }:$PATH"

    usage() {
      cat <<EOF
    Usage: $prog <file.AppImage> [app-options...]

    Mounts the AppImage read-only (no extraction) and runs it inside an FHS
    environment. Registered with binfmt_misc, so executable AppImages can
    also be run directly: ./file.AppImage
    EOF
    }

    appimageFile="''${1:-}"
    case "$appimageFile" in
      "")
        usage
        exit 1
        ;;
      -h | --help)
        usage
        exit 0
        ;;
    esac
    shift

    appimageFile="$(readlink -f "$appimageFile")"
    if [ ! -f "$appimageFile" ]; then
      echo "$prog: not a file: $appimageFile" >&2
      exit 1
    fi

    # AppImage magic lives at ELF offset 8: "AI\x01" (type 1) or "AI\x02" (type 2)
    magic="$(od -An -tx1 -j8 -N3 "$appimageFile" | tr -d ' \n')"
    case "$magic" in
      414902) ;;
      414901)
        echo "$prog: type-1 AppImages require extraction and are not supported: $appimageFile" >&2
        exit 1
        ;;
      *)
        echo "$prog: not an AppImage: $appimageFile" >&2
        exit 1
        ;;
    esac

    # Payload offset = end of the section header table (same method the
    # AppImage runtime itself uses).
    offset="$(readelf -h "$appimageFile" | awk 'NR==13{e_shoff=$5} NR==18{e_shentsize=$5} NR==19{e_shnum=$5} END{print e_shoff+e_shentsize*e_shnum}')"
    if [ -z "$offset" ] || [ "$offset" -le 0 ]; then
      echo "$prog: could not locate the squashfs payload in $appimageFile" >&2
      exit 1
    fi

    # The setuid fusermount3 wrapper lives here on NixOS (programs.fuse)
    [ -d /run/wrappers/bin ] && export PATH="/run/wrappers/bin:$PATH" || true

    # Reclaim mounts leaked by crashed/killed runners. Each run leaves a
    # .pid sidecar naming its owner; when the owner is gone the mount is
    # stale. Mounts without a sidecar are orphans of older/buggy runs and
    # are only touched when nothing uses them.
    shopt -s nullglob
    for stale in "''${TMPDIR:-/tmp}"/.appimage-mount.*; do
      [ -d "$stale" ] || continue
      grep -q " $stale " /proc/mounts || continue
      pidfile="$stale.pid"
      if [ -f "$pidfile" ]; then
        stalepid="$(cat "$pidfile" 2>/dev/null || true)"
        if [ -n "$stalepid" ] && kill -0 "$stalepid" 2>/dev/null; then
          continue # owner still alive, mount in use
        fi
      elif fuser -sm "$stale" >/dev/null 2>&1; then
        continue # no owner recorded but something is using it
      fi
      fusermount3 -u -z "$stale" 2>/dev/null || umount -l "$stale" 2>/dev/null || true
      rm -f "$pidfile"
      rmdir "$stale" 2>/dev/null || true
    done

    mountdir="$(mktemp -d "''${TMPDIR:-/tmp}/.appimage-mount.XXXXXX")"
    echo $$ > "$mountdir.pid"
    cleanup() {
      # Only drop the pidfile once the mount is really gone; if unmounting
      # fails (e.g. the app ignores TERM and still uses the mount) leave the
      # sidecar for the stale sweep and let a reaper retry in the background.
      if fusermount3 -u "$mountdir" 2>/dev/null || umount "$mountdir" 2>/dev/null; then
        rm -f "$mountdir.pid"
        rmdir "$mountdir" 2>/dev/null || true
      else
        (
          for _ in $(seq 1 300); do
            fuser -sm "$mountdir" >/dev/null 2>&1 || break
            sleep 1
          done
          fusermount3 -u -z "$mountdir" 2>/dev/null || umount -l "$mountdir" 2>/dev/null || true
          rm -f "$mountdir.pid"
          rmdir "$mountdir" 2>/dev/null || true
        ) &
        disown
      fi
    }
    trap cleanup EXIT INT TERM

    if ! squashfuse -o offset="$offset" "$appimageFile" "$mountdir"; then
      echo "$prog: failed to mount $appimageFile" >&2
      exit 1
    fi

    # Entry point: AppRun if present, else the Exec= of the bundled .desktop
    entry=""
    appargs=()
    if [ -x "$mountdir/AppRun" ]; then
      entry="$mountdir/AppRun"
    else
      desktop="$(find "$mountdir" -maxdepth 3 -name '*.desktop' -print -quit 2>/dev/null || true)"
      if [ -n "$desktop" ]; then
        read -r -a execargs <<<"$(sed -n 's/^Exec=//p' "$desktop" | head -1 | sed 's/%[FfUu]//g')"
        if [ "''${#execargs[@]}" -gt 0 ]; then
          exe="''${execargs[0]}"
          appargs=("''${execargs[@]:1}")
          for cand in "$mountdir/$exe" "$mountdir/usr/bin/$exe" "$mountdir/usr/$exe" "$mountdir/bin/$exe"; do
            if [ -x "$cand" ]; then
              entry="$cand"
              break
            fi
          done
        fi
      fi
    fi
    if [ -z "$entry" ]; then
      echo "$prog: no AppRun or Exec= entry point found in $appimageFile" >&2
      exit 1
    fi

    export APPIMAGE="$appimageFile"
    export OWD="$PWD"
    # Multi-binary AppImages dispatch on the invocation name in AppRun.
    export ARGV0="$(basename "$entry")"

    # Wait for the app instead of exec'ing, so the EXIT trap unmounts.
    "${appimageEnv}/bin/appimage" "$mountdir" "$entry" "$appimageFile" "''${appargs[@]}" "$@"
  '';
in {
  options.features.compat.appimage = lib.mkOption {
    type = lib.types.bool;
    default = config.features.compat.enable && false;
  };

  config = lib.mkIf cfg {
    programs.fuse.enable = true;

    environment.systemPackages = [appimage];

    # AppImages carry the "AI\x01"/"AI\x02" marker at ELF offset 8, so this
    # magic matches AppImages only — regular ELF binaries are unaffected.
    boot.binfmt.registrations = let
      common = {
        wrapInterpreterInShell = false;
        interpreter = lib.getExe appimage;
        recognitionType = "magic";
        offset = 0;
        mask = ''\xff\xff\xff\xff\x00\x00\x00\x00\xff\xff\xff'';
      };
    in {
      appimage_type_1 =
        common
        // {magicOrExtension = ''\x7fELF....AI\x01'';};
      appimage_type_2 =
        common
        // {magicOrExtension = ''\x7fELF....AI\x02'';};
    };
  };
}
