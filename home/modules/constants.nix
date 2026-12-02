{
  email = "ajm.dosreis.daponte@gmail.com";
  fullname = "Alexandre Dos Reis";
  # Where this repo is checked out on disk, relative to $HOME. Nix only sees the
  # flake's store copy, not the working tree, so out-of-store symlinks and nh must
  # be told the live location explicitly.
  flakeDir = "dev/nix-config";
  # This is not the nix package name but rather the name installed on the system
  font = "Maple Mono NF";
  editor = "nvim";
  cursor = {
    pkgs = "bibata-cursors";
    theme = "Bibata-Modern-Ice";
    size = 32;
  };
  colors = {
    background = "#072329";
    cursor = "#708183";
    palette = builtins.fromJSON (builtins.readFile ./colors/palette.json);
  };
  # This allows to install npm packages globally with: `npm i -g <some-package>`
  # Not available in nixpkgs
  npm.packages.path = "~/.npm-packages";
}
