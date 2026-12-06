{inputs, ...}: {
  imports = [
    # Enabling this makes the cache compile the kernel for surface go
    inputs.nixos-hardware.nixosModules.microsoft-surface-go

    ../_base/configuration.nix
    ./features.nix
  ];

  networking.hostName = "cache-boot";
}
