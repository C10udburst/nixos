{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.server.web.vaultwarden;
  storage = config.features.server.web.storage;
  baseDomain = config.features.server.web.core.baseDomain or "example.com";
  autheliaEnabled = config.features.server.web.authelia.enable or false;
  webHelper = import ./_webService.nix {inherit config lib pkgs;};
in {
  options.features.server.web.vaultwarden = lib.mkOption {
    type = lib.types.bool;
    default = config.features.server.web.enable && true;
  };

  config = lib.mkIf cfg (
    lib.mkMerge [
      (webHelper.mkWebApp {
        name = "vault";
        aliases = [
          "passwd"
          "vaultwarden"
        ];
        port = 8222;
        # Never suspend: a password manager has to answer on the first request,
        # and the Sablier wake-up round-trip is one more thing between the user
        # and the vault they are already late for.
        oidc = {
          id = "vaultwarden";
          name = "Vaultwarden";
          pkce = true;
          redirectUris = [
            "https://vault.${baseDomain}/identity/connect/oidc-signin"
          ];
        };
      })
      {
        age.secrets.vaultwarden-env = {
          file = ../../../secrets/vaultwarden-env.age;
        };

        systemd.tmpfiles.rules = [
          "d ${storage}/vaultwarden 2750 vaultwarden web - -"
        ];

        systemd.services.vaultwarden.serviceConfig.ReadWritePaths = [
          "${storage}/vaultwarden"
        ];

        services.vaultwarden = {
          enable = true;
          environmentFile = config.age.secrets.vaultwarden-env.path;
          config =
            {
              ROCKET_PORT = 8222;
              ENABLE_WEBSOCKET = true;
              DATA_FOLDER = "${storage}/vaultwarden";
              DOMAIN = "https://vault.${baseDomain}";
            }
            // lib.optionalAttrs autheliaEnabled {
              SSO_ENABLED = true;
              SSO_AUTHORITY = "https://auth.${baseDomain}";
              SSO_CLIENT_ID = "vaultwarden";
              SSO_SCOPES = "openid email profile";
              SSO_REDIRECT_URL = "https://vault.${baseDomain}/identity/connect/oidc-signin";
            };
        };
      }
    ]
  );
}
