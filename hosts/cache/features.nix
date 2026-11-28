_: {
  features = {
    core = {
      boot = {
        systemd = false;
        grub32 = true;
      };
      hardware = {
        ddc = true;
        touchscreen = true;
      };
    };

    services = {
      weylus = true;
      usbip = true;
    };

    gui = {
      apps = {
        brave.apps = {
          office = true;
          social = {
            discord = true;
            telegram = true;
          };
        };
        threed.freecad.enable = false;
        threed.blender = false;
      };
      desktop = {
        driftwm = {
          enable = true;
          stevia = true;
        };
      };
      dev = {
        enable = true;
        documents.enable = false;
        arduino.enable = true;
        android = {
          dev = true;
          jadx = true;
        };
        programming = {
          go = false;
          kotlin = false;
          rust = false;
          node = false;
        };
      };
    };

    server = {
      enable = true;
      web.enable = true;
    };

    shell.utils.llm.pi.web = {
      enable = true;
      dash.enable = true;
    };

    compat = {
      wine = true;
      waydroid = true;
      podman.enable = true;
    };
  };
}
