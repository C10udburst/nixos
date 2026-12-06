{
  self,
  nixpkgs,
  ...
} @ inputs: let
  # Local copy only as fallback for when the import-tree module is not available
  importTree = inputs.import-tree or (import ./lib/import-tree.nix);
  dendriticModules = importTree ./modules;

  mkHost = {
    hostName,
    system ? "x86_64-linux",
  }:
    nixpkgs.lib.nixosSystem {
      inherit system;
      specialArgs = {
        inherit inputs self;
      };
      modules = [
        ./hosts/${hostName}/configuration.nix
        inputs.home-manager.nixosModules.home-manager
        inputs.stylix.nixosModules.stylix
        (inputs.nixcache-oci.nixosModules.default or {})
        (inputs.agenix.nixosModules.default or {})
        {
          home-manager.useGlobalPkgs = true;
          home-manager.useUserPackages = true;
          home-manager.users.cloudburst = {
            imports = [inputs.plasma-manager.homeModules.plasma-manager];
          };
        }
        dendriticModules
      ];
    };

  # Cache workers: every hosts/cache/<name> directory (except _-prefixed shared
  # bases) becomes a cache-<name> configuration. CI builds core first, then
  # the rest in parallel (see .github/workflows/build-and-cache.yml).
  cacheWorkers =
    builtins.filter
    (name:
      builtins.substring 0 1 name
      != "_"
      && builtins.pathExists (./hosts/cache/${name}/configuration.nix))
    (builtins.attrNames (builtins.readDir ./hosts/cache));

  cacheConfigs = builtins.listToAttrs (map
    (name: {
      name = "cache-${name}";
      value = mkHost {hostName = "cache/${name}";};
    })
    cacheWorkers);
in {
  nixosConfigurations =
    {
      nixos-lxc = mkHost {hostName = "nixos-lxc";};
      zeph = mkHost {hostName = "zeph";};
      brix0 = mkHost {hostName = "brix0";};
      cloudburst-desktop = mkHost {hostName = "cloudburst-desktop";};
      cloudburst-laptop = mkHost {hostName = "cloudburst-laptop";};
      cloudburst-tablet = mkHost {hostName = "cloudburst-tablet";};
      surface = mkHost {hostName = "surface";};
      bootstrap = mkHost {hostName = "bootstrap";};
    }
    // cacheConfigs;

  packages.x86_64-linux = {
    iso = self.nixosConfigurations.bootstrap.config.system.build.isoImage;
    bootstrap-iso = self.nixosConfigurations.bootstrap.config.system.build.isoImage;
    # Live-ISO variant of the surface host. Enable after uncommenting
    # installation-cd-base.nix in hosts/surface/configuration.nix:
    # surface-iso = self.nixosConfigurations.surface.config.system.build.isoImage;
  };
}
