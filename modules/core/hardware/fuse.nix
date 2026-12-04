{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.core.hardware;
in {
  options.features.core.hardware.fuse = lib.mkOption {
    type = lib.types.bool;
    default = config.features.core.hardware.enable && true;
  };

  config = lib.mkIf cfg.fuse {
    # 26.11 made this module opt-in; consumers must enable it themselves.
    programs.fuse.enable = true;
    programs.fuse.userAllowOther = true;

    # adbfs-rootless was dropped together with fuse2; adb from features.gui.dev.android covers devices.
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
        options = [
          "x-systemd.automount"
          "noauto"
          "_netdev"
          "x-systemd.mount-timeout=2s"
          "uid=1000"
          "gid=100"
          "credentials=${config.age.secrets.smb-secrets.path}"
        ];
      };

      "/mnt/dane" = lib.mkIf (config.networking.hostName != "cloudburst-desktop") {
        device = "//cloudburst-desktop/dane";
        fsType = "cifs";
        options = [
          "x-systemd.automount"
          "noauto"
          "_netdev"
          "x-systemd.mount-timeout=2s"
          "uid=1000"
          "gid=100"
          "credentials=${config.age.secrets.smb-secrets.path}"
        ];
      };
    };
  };
}
