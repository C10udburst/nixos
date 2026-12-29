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
  # --class pins the window's WM_CLASS / Wayland app_id to the desktop
  # item's own ID, so driftwm (and other tools) resolve the window back
  # to this entry instead of chromium's per-profile generated class.
  appId = "webapp-${sanitizedName}";
in
  pkgs.makeDesktopItem {
    name = appId;
    desktopName = name;
    exec = "chromium --class=${appId} --app=${url}${windowSizeArg}";
    icon =
      if icon != ""
      then icon
      else "chromium-browser";
    startupWMClass = appId;
    terminal = false;
    type = "Application";
    inherit categories;
    comment =
      if comment != ""
      then comment
      else "${name} Web Application";
  }
