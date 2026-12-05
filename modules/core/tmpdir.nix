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
    systemd.tmpfiles.rules =
      [
        "q /tmp 1777 root root abcmBM:7d"
        "q /var/tmp 1777 root root abcmBM:30d"
        "x /tmp/.*-unix"
        "x /tmp/systemd-private-%b-*"
        "X /tmp/systemd-private-%b-*/tmp"
      ]
      ++ lib.mapAttrsToList (dir: age: "e ${home}/${dir} - - - ${age}") homeCacheDirs;
  };
}
