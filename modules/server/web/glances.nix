{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.server.web.glances;
  webHelper = import ./_webService.nix {inherit config lib pkgs;};
  port = 61208;
  name = "glances";
  # glances 5.x filters the Host header (DNS-rebinding guard); behind Caddy the
  # public vhost must be allowlisted, loopback kept for local access.
  allowedHosts = lib.concatStringsSep ", " [
    "${name}.${config.features.server.web.core.baseDomain}"
    "localhost"
    "127.0.0.1"
  ];
in {
  options.features.server.web.glances = lib.mkOption {
    type = lib.types.bool;
    default = config.features.server.web.enable && true;
  };

  config = lib.mkIf cfg (
    lib.mkMerge [
      (webHelper.mkWebApp {
        inherit name;
        aliases = [
          "glance"
          "monitor"
        ];
        port = port;
        suspend = "glances.service";
      })
      {
        services.glances = {
          enable = true;
          port = port;
          extraArgs = [
            "-B"
            "127.0.0.1"
            "--webserver"
          ];
        };

        environment.etc."glances/glances.conf".text = ''
          [outputs]
          webui_allowed_hosts = ${allowedHosts}
        '';
      }
    ]
  );
}
