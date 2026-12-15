_: {
  features = {
    core = {
      hardware = {
        fuse = true;
        pipewire = false;
        nvidia = true;
        laptop-server = true;
        unattended = true;
      };
    };
    gui = {
      enable = false;
      dev = {
        android = {
          enable = true;
          scrcpy = false;
          dev = true;
        };
        python.enable = true;
        gh = true;
      };
      apps.editors.vscode.web = {
        enable = true;
        domain = "code.zeph.wilkins.pl.eu.org";
      };
    };
    server = {
      enable = true;
      llm.ollama = {
        enable = true;
        models = [
          "gemma3:1b"
          "qwen3.5:2b"
          "fixt/home-3b-v3:q4_k_m"
        ];
      };
      web = {
        # every web app defaults off; caddy, TLS, the redirect vhosts and the
        # three services that run on this host are lifted
        enable = false;
        core = {
          enable = true;
          baseDomain = "zeph.wilkins.pl.eu.org";
        };
        ssl.enable = true;
        redirect.enable = true;
        tailscale.enable = true;
        pi = true;
        code = true;
        pi-dash = true;
      };
    };
    services = {
      waypipe = true;
      tailscale.enable = true;
    };
    shell.utils.llm.pi.web = {
      enable = true;
      # caddy forwards the original Host header, so accept both this host's
      # own vhost and the one brix0 proxies through
      allowedHosts = [
        "pi.zeph.wilkins.pl.eu.org"
        "pi.brix0.wilkins.pl.eu.org"
      ];
      dash.enable = true;
    };
    compat.podman.enable = true;
  };
}
