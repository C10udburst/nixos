{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.shell.scripts.media;
  # EVO-X2 gateway, taken from the shared llm catalog (the single source of truth)
  gatewayUrl = lib.removeSuffix "/v1" (import ../../utils/llm/_evo-x2.nix).baseUrl;
  icat = pkgs.writeShellScriptBin "icat" (builtins.readFile ./_icat.sh);
  palette = pkgs.writeShellScriptBin "palette" (builtins.readFile ./_palette.sh);
  video8mb = pkgs.writers.writePython3Bin "video8mb" {} (builtins.readFile ./_video8mb.py);
  qwen-img = pkgs.writers.writePython3Bin "qwen-img" {libraries = with pkgs.python3Packages; [pillow requests];} (builtins.readFile (pkgs.replaceVars ./_qwen-img.py {inherit gatewayUrl;}));
  datauri = pkgs.writeShellApplication {
    name = "datauri";
    # coreutils provides base64, file provides the mime sniffing; both stay wrapper-local
    runtimeInputs = [pkgs.coreutils pkgs.file];
    text = builtins.readFile ./_datauri.sh;
  };
in {
  options.features.shell.scripts.media = lib.mkOption {
    type = lib.types.bool;
    default = config.features.shell.scripts.enable && true;
  };

  config = lib.mkIf cfg {
    environment.systemPackages = [
      icat
      palette
      video8mb
      qwen-img
      datauri
      pkgs.chafa
      pkgs.libsixel
    ];
  };
}
