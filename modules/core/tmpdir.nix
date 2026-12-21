{
  config,
  lib,
  ...
}: let
  cfg = config.features.core.tmpdir;
  home = config.users.users.cloudburst.home or "/home/cloudburst";
  # Age-based cleanup for user caches. Type "e" only touches directories that
  # already exist, so hosts without a given toolchain stay untouched.
  homeCacheDirs = {
    ".cache" = "30d";
    ".local/share/Trash" = "30d";
    ".gradle/caches" = "30d";
    ".gradle/daemon" = "30d";
    ".gradle/wrapper" = "30d";
    ".npm/_cacache" = "30d";
    ".npm/_logs" = "30d";
    ".cargo/registry/cache" = "30d";
    ".cargo/registry/src" = "30d";
    ".bun/install/cache" = "30d";
    "go/pkg/mod" = "30d";
  };
in {
  options.features.core.tmpdir = lib.mkOption {
    type = lib.types.bool;
    default = config.features.core.enable && true;
  };

  config = lib.mkIf cfg {
    # /tmp lives on a size-capped tmpfs; slow devices get the tighter cap.
    boot.tmp.useTmpfs = true;
    boot.tmp.tmpfsSize =
      if config.features.core.hardware.slow
      then "7G"
      else "14G";

    systemd.tmpfiles.rules =
      # /tmp is a volatile tmpfs (empty at boot, mode owned by the mount).
      # Upstream's tmp.conf ages it 10d daily and systemd-tmp.conf excludes
      # PrivateTmp dirs, so only the *-unix socket-dir exclusion (protects
      # .X11-unix et al. from the aging) and disk-backed /var/tmp need rules.
      [
        "x /tmp/.*-unix"
        "q /var/tmp 1777 root root abcmBM:30d"
      ]
      ++ lib.mapAttrsToList (dir: age: "e ${home}/${dir} - - - ${age}") homeCacheDirs;
  };
}
