{
  pkgs,
  pkgs-unstable,
  ...
}: {
  home.packages = [
    pkgs-unstable.herdr
    pkgs-unstable.herdr-desktop
    pkgs.tuios
  ];
}
