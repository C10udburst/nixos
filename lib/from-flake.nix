{
  lib,
  pkgs,
  ...
}: let
  system = pkgs.stdenv.hostPlatform.system;
  sysPkgs = input:
    if input ? packages && input.packages ? ${system}
    then input.packages.${system}
    else {};
  pick = input: names: let
    available = sysPkgs input;
    found = lib.findFirst (n: available ? ${n}) null names;
  in
    if found == null
    then null
    else available.${found};
  # strict wrapper: a clear throw beats a null that surfaces later as a type error
  strict = what: v:
    if v == null
    then throw "flake input does not expose packages.${system}.${what}"
    else v;
in {
  # helpers.fromFlake input → input.packages.${system}.default. Throws when the
  # flake does not expose it.
  fromFlake = input: strict "default" (pick input ["default"]);

  # helpers.fromFlakeAttr input attr → input.packages.${system}.attr; throws
  # when missing. attr may be a list of names; the first one the flake exposes
  # wins.
  fromFlakeAttr = input: attr: let
    names =
      if builtins.isList attr
      then attr
      else [attr];
  in
    strict (lib.concatStringsSep "/" names) (pick input names);

  # helpers.fromFlakeSet input → input.packages.${system}, or {} when the flake
  # does not expose packages for this system.
  fromFlakeSet = input: sysPkgs input;
}
