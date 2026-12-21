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

    # An open file handle on a CIFS share (e.g. a file an editor left open)
    # makes umount fail with EBUSY and stalls shutdown retrying it; lazily
    # detach the shares afterwards so poweroff never waits on them.
    systemd.services.cifs-lazy-umount = {
      description = "Lazy-unmount CIFS shares before shutdown";
      # Stop ordering is the reverse of start ordering: the mount units get
      # their clean umount attempt first, this service lazily detaches after.
      before = ["umount.target" "mnt-brix0.mount" "mnt-dane.mount"];
      wantedBy = ["multi-user.target"];
      path = [pkgs.gnugrep pkgs.util-linux];
      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
        ExecStart = "${pkgs.coreutils}/bin/true";
        ExecStop = pkgs.writeShellScript "cifs-lazy-umount" ''
          # Lazy-detach every CIFS mount: a clean umount fails with EBUSY while
          # any handle is open, MNT_DETACH always succeeds at once.
          # Snapshot first: detaching a mount mutates /proc/mounts mid-loop.
          mounts=$(cat /proc/mounts)
          while read -r _dev mnt fstype _rest; do
            [ "$fstype" = cifs ] || continue
            # Undo /proc/mounts octal escapes (\040 space, \011 tab, \012 nl, \134 \)
            mnt=$(printf '%b' "$mnt")
            echo "cifs-lazy-umount: detaching $mnt"
            umount -l "$mnt" || echo "cifs-lazy-umount: could not detach $mnt" >&2
          done <<< "$mounts"
        '';
      };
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
