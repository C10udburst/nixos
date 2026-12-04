{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.features.shell.utils.llm.antigravity;
  llmEnabled = config.features.shell.utils.llm.enable;
in {
  options.features.shell.utils.llm.antigravity = lib.mkOption {
    type = lib.types.bool;
    default = llmEnabled && true;
  };

  # antigravity(-cli) is in nixpkgs since 26.11, so the antigravity-nix input is gone.
  config = lib.mkIf cfg {
    environment.systemPackages = [pkgs.antigravity-cli];
  };
}
