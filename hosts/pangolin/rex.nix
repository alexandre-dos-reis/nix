{
  pkgs,
  pkgs-unstable,
  inputs,
  ...
}: {
  imports = [
    inputs.rex.nixosModules.default
  ];
  environment.systemPackages = with pkgs; [
    (inputs.renux.packages.${pkgs.stdenv.hostPlatform.system}.default.overrideAttrs (_: {
      nativeBuildInputs = [pkgs-unstable.zig_0_17 pkgs.pkg-config pkgs.wrapGAppsHook4];
      buildInputs = with pkgs; [gtk4 libadwaita librsvg poppler libepoxy fontconfig];
    }))
  ];

  services.rex.enable = true;
}
