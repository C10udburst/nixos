{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.server.web.code;
  webHelper = import ./_webService.nix {inherit config lib pkgs;};
  vscode = config.features.gui.apps.editors.vscode;
in {
  options.features.server.web.code = lib.mkOption {
    type = lib.types.bool;
    default = config.features.server.web.enable && true;
  };

  config = lib.mkIf cfg (
    webHelper.mkWebApp {
      name = "code";
      aliases = [
        "codium"
        "vscodium"
        "vscode"
      ];
      # the service runs on this host whenever the web editor is enabled here
      upstream =
        if vscode.web.enable
        then "127.0.0.1:${toString vscode.web.port}"
        else "zeph:${toString vscode.web.port}";
    }
  );
}
