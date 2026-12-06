_: {
  imports = [
    ../_base/configuration.nix
    ./features.nix
  ];

  networking.hostName = "cache-desktop";
}
