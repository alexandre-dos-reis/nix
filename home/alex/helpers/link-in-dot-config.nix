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
  #   linkInDotConfig = [./nvim];
  #   # ~/.config/nvim -> <flakeDir>/<dir of this module>/nvim
  #
  # Each link is named after the last segment of the path. Modules can each set
  # their own list; home-manager concatenates them.
  options.linkInDotConfig = lib.mkOption {
    type = lib.types.listOf lib.types.path;
    default = [];
    example = lib.literalExpression "[./nvim ./kitty]";
    description = ''
      Directories (path literals inside this flake) to link into ~/.config as
      out-of-store symlinks pointing at the live checkout.
    '';
  };

  config.home.file = lib.listToAttrs (map (path: {
      name = ".config/${baseNameOf path}";
      value.source = config.lib.file.mkOutOfStoreSymlink (toLivePath path);
    })
    config.linkInDotConfig);
}
