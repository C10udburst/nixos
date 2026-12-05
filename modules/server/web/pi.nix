{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.server.web.pi;
  webHelper = import ./_webService.nix {inherit config lib pkgs;};
  piWeb = config.features.shell.utils.llm.pi.web;
in {
  options.features.server.web.pi = lib.mkOption {
    type = lib.types.bool;
    default = config.features.server.web.enable && true;
  };

  config = lib.mkIf cfg (
    webHelper.mkWebApp {
      name = "pi";
      # no "zeph" alias: it collides with zeph's own base domain, making the
      # redirect vhost match its apex host
      aliases = [
        "pi-web"
        "pi-agent"
      ];
      # the service runs on this host whenever pi-web is enabled here
      upstream =
        if piWeb.enable
        then "127.0.0.1:${toString piWeb.port}"
        else "zeph:${toString piWeb.port}";
    }
  );
}
