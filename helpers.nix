inputs: let
  outputs = inputs.self.outputs;
  nixpkgs = inputs.nixpkgs;
  flattenList = nixpkgs.lib.lists.flatten;
in {
  mkHomes = list:
    builtins.listToAttrs (flattenList (map (host: (map (user: {
        name = "${user.username}@${host.hostname}";
        value = inputs.home-manager.lib.homeManagerConfiguration {
          pkgs = import nixpkgs {
            system = host.system;
            config.allowUnfree = true;
          };
          extraSpecialArgs = {
            inherit inputs outputs host user;
            pkgs-unstable = import inputs.nixpkgs-unstable {
              system = host.system;
              config.allowUnfree = true;
            };
          };
          modules = [
            # Link applications defined by Home-Manager to host
            ({config, ...}: {
              xdg = {
                enable = true;
                mime.enable = true;
                systemDirs.data = ["${config.home.homeDirectory}/.nix-profile/share/applications"];
              };
            })
            # Usefull for non-nixos linux system
            {targets.genericLinux.enable = true;}
            # Load home config
            {home.username = user.username;}
            ./home/${user.username}/home.nix
          ];
        };
      })
      host.users))
    list));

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
