inputs: let
  # "caddy" -> modules/nixos/caddy.nix, "keyboard-layout" -> modules/nixos/keyboard-layout/
  commonModule = name: let
    file = ../modules/nixos/${name}.nix;
  in
    if builtins.pathExists file
    then file
    else ../modules/nixos/${name};
  flakeDir = import ./flakeDir.nix;
  outputs = inputs.self.outputs;
in {
  mkSystems = list:
    builtins.listToAttrs (map (host: {
        name = host.hostname;
        value = inputs.nixpkgs.lib.nixosSystem {
          system = host.system;
          specialArgs = {
            inherit inputs host outputs flakeDir;
            pkgs-unstable = import inputs.nixpkgs-unstable {
              system = host.system;
              config.allowUnfree = true;
            };
          };
          modules = [
            # Allow unfree packages.
            {nixpkgs.config.allowUnfree = true;}

            # Call host config
            (inputs.import-tree ([../hosts/${host.hostname} ../modules/nixos/base.nix] ++ map commonModule host.nixosModules))

            # Call Home-manager module
            inputs.home-manager.nixosModules.home-manager
            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;
                users.alex = {
                  home.username = "alex";
                  imports = [
                    ./links.nix
                    ../modules/home/home.nix
                    # .config.<name> dirs are linked (links.nix), never imported as modules.
                    ((inputs.import-tree.filterNot (inputs.nixpkgs.lib.hasInfix "/.config.")) (map (m: ../modules/home/${m}) host.homeModules))
                  ];
                };
                extraSpecialArgs = {
                  inherit inputs host outputs flakeDir;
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
