_: {
  features = {
    core = {
      hardware = {
        fuse = false;
        pipewire = false;
        unattended = true;
      };
      java = false;
    };
    gui.enable = false;
    server = {
      enable = true;
      samba = {
        enable = true;
        paths = ["/opt/dane"];
      };
      web = {
        enable = true;
        # these now run on zeph and serve their own domain; brix0 must not
        # duplicate the vhosts
        pi = false;
        code = false;
        pi-dash = false;
      };
    };
    services = {
      flaresolverr.enable = true;
      rclone.enable = false;
      tailscale = {
        exitNode = true;
        interface = "enp0s31f6";
      };
      waypipe = false;
    };
    shell.utils.llm.enable = false;
    compat.podman.enable = true;
  };
}
