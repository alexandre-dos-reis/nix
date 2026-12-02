{
  pkgs,
  pkgs-unstable,
  ...
}: {
  home.packages = [
    pkgs.nix-inspect # inspect flake in a nice interface
    pkgs.nixos-rebuild
    pkgs-unstable.devenv
  ];
}
