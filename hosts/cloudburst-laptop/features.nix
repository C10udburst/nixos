_: {
  features = {
    core.hardware = {
      mobile = true;
      nvidia = true;
    };

    services = {
      weylus = true;
      usbip = true;
      vpn.openvpn = true;
    };

    gui = {
      apps = {
        browser.apps.office = true;
      };
      games.enable = true;
      dev.enable = true;
    };

    compat = {
      wine = true;
      podman.enable = true;
      appimage = true;
    };
  };
}
