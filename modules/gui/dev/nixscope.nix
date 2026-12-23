{
  config,
  lib,
  pkgs,
  inputs,
  ...
}: let
  devEnabled = config.features.gui.dev.enable;
  cfg = config.features.gui.dev.nixscope;
  system = pkgs.stdenv.hostPlatform.system;
  hasPkg = inputs ? nixscope && inputs.nixscope ? packages;
  nixscopePkg =
    if hasPkg
    then inputs.nixscope.packages.${system}.nixscope
    else null;
in {
  options.features.gui.dev.nixscope = lib.mkOption {
    type = lib.types.bool;
    default = devEnabled && true;
  };

  config = lib.mkMerge [
    {
      flake-file.inputs = {
        # Private repo: fetched over SSH (CI has the SSH key + PAT fallback).
        nixscope = {
          url = "git+ssh://git@github.com/C10udburst/nixscope.git";
          inputs.nixpkgs.follows = "nixpkgs";
        };
      };
    }
    (lib.mkIf (cfg && hasPkg) {
      environment.systemPackages = [nixscopePkg];
    })
  ];
}
