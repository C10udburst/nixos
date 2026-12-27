{
  config,
  lib,
  pkgs,
  inputs,
  helpers,
  ...
}: let
  devEnabled = config.features.gui.dev.enable;
  cfg = config.features.gui.dev.nixscope;
  colors = config.lib.stylix.colors.withHashtag;
  base16Keys = [
    "base00"
    "base01"
    "base02"
    "base03"
    "base04"
    "base05"
    "base06"
    "base07"
    "base08"
    "base09"
    "base0A"
    "base0B"
    "base0C"
    "base0D"
    "base0E"
    "base0F"
  ];
  theme = config.stylix.base16Scheme;
  themeYaml = (pkgs.formats.yaml {}).generate "nixscope-theme.yaml" {
    system = "base16";
    name = theme.scheme;
    author = theme.author;
    variant = config.stylix.polarity;
    palette = lib.genAttrs base16Keys (key: colors.${key});
  };
  nixscopePkg = helpers.fromFlakeAttr inputs.nixscope "nixscope";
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
    (lib.mkIf cfg {
      environment.systemPackages = [nixscopePkg];

      home-manager.users.cloudburst.xdg.configFile."nixscope/theme.yaml" = {
        source = themeYaml;
        force = true;
      };
    })
  ];
}
