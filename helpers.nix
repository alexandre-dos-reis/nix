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
            users = host.users;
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
                users = builtins.listToAttrs (map (user: {
                    name = user.username;
                    value = {
                      home.username = user.username;
                      imports = [./home/${user.username}/home.nix];
                    };
                  })
                  host.users);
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
