# Shared skeleton for every cache worker in this directory. Each worker's
# configuration.nix imports this plus its own features.nix.
_: {
  imports = [
    ./hardware-configuration.nix
    ./home-manager.nix
  ];

  system.stateVersion = "26.05";
}
