inputs: let
  outputs = inputs.self.outputs;
in {
  mkSystems = list:
    builtins.listToAttrs (map (host: {
        name = host.hostname;
        value = inputs.nixpkgs.lib.nixosSystem {
          system = host.system;
          specialArgs = {
            inherit inputs host outputs;
            pkgs-unstable = import inputs.nixpkgs-unstable {
              system = host.system;
              config.allowUnfree = true;
            };
          };
          modules = [
            # Allow unfree packages.
            {nixpkgs.config.allowUnfree = true;}

            # Call host config
            ./hosts/nixos/${host.hostname}

            # Call Home-manager module
            inputs.home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.alex = {
                  home.username = "alex";
                  imports = [
                    ./home/alex/home.nix
                    ./home/alex/hosts/${host.hostname}
                  ];
                };
                extraSpecialArgs = {
                  inherit inputs outputs host;
                  pkgs-unstable = import inputs.nixpkgs-unstable {
                    system = host.system;
                    config.allowUnfree = true;
                  };
                };
              };
            }
          ];
        };
      })
      list);
}
