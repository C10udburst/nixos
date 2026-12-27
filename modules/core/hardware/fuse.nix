{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.core.hardware;
  # A silently-dead CIFS server is only detected after 3 * echo_interval
  # seconds; until then every op on the mount (even df) blocks.
  cifsShareOptions = [
    "x-systemd.automount"
    "noauto"
    "_netdev"
    "x-systemd.mount-timeout=2s"
    "soft"
    "echo_interval=10"
    "uid=1000"
    "gid=100"
    "credentials=${config.age.secrets.smb-secrets.path}"
  ];
in {
  options.features.core.hardware.fuse = lib.mkOption {
    type = lib.types.bool;
    default = config.features.core.hardware.enable && true;
  };

  config = lib.mkIf cfg.fuse {
    programs.fuse.enable = true;
    programs.fuse.userAllowOther = true;

    environment.systemPackages = [
      pkgs.cifs-utils
      pkgs.sshfs
    ];

    age.secrets.smb-secrets = {
      file = ../../../secrets/smb-secrets.age;
    };

    fileSystems = {
      "/mnt/brix0" = lib.mkIf (config.networking.hostName != "brix0") {
        device = "//brix0/dane";
        fsType = "cifs";
        options = cifsShareOptions;
      };

      "/mnt/dane" = lib.mkIf (config.networking.hostName != "cloudburst-desktop") {
        device = "//cloudburst-desktop/dane";
        fsType = "cifs";
        options = cifsShareOptions;
      };
    };
  };
}
