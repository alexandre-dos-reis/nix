{
  config,
  lib,
  inputs,
  ...
}: let
  inherit (import ../constants.nix) flakeDir;

  # A path literal (`./nvim`) is copied to the nix store, which is read-only and
  # frozen at build time. To get an editable, out-of-store symlink we map it back
  # to the same location in the live checkout (see `flakeDir` in constants.nix).
  storeRoot = toString inputs.self;
  liveRoot = "${config.home.homeDirectory}/${flakeDir}";

  toLivePath = path: let
    stored = toString path;
  in
    assert lib.assertMsg (lib.hasPrefix storeRoot stored)
    "linkInDotConfig: ${stored} is not inside this flake (${storeRoot}); pass a path literal such as ./nvim";
      liveRoot + lib.removePrefix storeRoot stored;
in {
  # Usage, from any home-manager module:
  #
  #   home.file = config.lib.dotfiles.linkInDotConfig ./nvim;
  #   # ~/.config/nvim -> <flakeDir>/<dir of this module>/nvim
  #
  # The link is named after the last segment of the path. The result is an
  # attrset for `home.file`, so several calls can be combined with `lib.mkMerge`.
  lib.dotfiles.linkInDotConfig = path: {
    ".config/${baseNameOf path}".source =
      config.lib.file.mkOutOfStoreSymlink (toLivePath path);
  };
}
