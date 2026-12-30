{
  lib,
  pkgs,
}: {
  homelab ? "",
  domain ? "brix0.wilkins.pl.eu.org",
  url ? (
    if homelab != ""
    then "https://${homelab}.${domain}/"
    else ""
  ),
  name,
  icon ? "",
  size ? "",
  comment ? "",
  categories ? [
    "Network"
    "WebBrowser"
  ],
}: let
  sanitizedName = lib.strings.toLower (
    builtins.replaceStrings
    [
      " "
      "/"
      ":"
      "."
    ]
    [
      "-"
      "-"
      ""
      "-"
    ]
    name
  );
  windowSizeArg =
    if size != ""
    then " --window-size=${size}"
    else "";
  appId = "webapp-${sanitizedName}";
  # Wayland: chromium ignores --class and derives app_id from the URL:
  # chrome-<host>__-<profile-dir>. startupWMClass must match that.
  urlHost = let
    m = builtins.match "https?://([^/]+).*" url;
  in
    if m == null
    then ""
    else builtins.head m;
  waylandClass = "chrome-${urlHost}__-Default";
in
  pkgs.makeDesktopItem {
    name = appId;
    desktopName = name;
    exec = "chromium --class=${appId} --app=${url}${windowSizeArg}";
    icon =
      if icon != ""
      then icon
      else "chromium-browser";
    startupWMClass =
      if urlHost != ""
      then waylandClass
      else appId;
    terminal = false;
    type = "Application";
    inherit categories;
    comment =
      if comment != ""
      then comment
      else "${name} Web Application";
  }
