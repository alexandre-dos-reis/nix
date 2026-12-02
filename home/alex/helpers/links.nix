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

  toLivePath = optionName: path: let
    stored = toString path;
  in
    assert lib.assertMsg (lib.hasPrefix storeRoot stored)
    "${optionName}: ${stored} is not inside this flake (${storeRoot}); pass a path literal such as ./nvim";
      liveRoot + lib.removePrefix storeRoot stored;

  # Each link is named after the last segment of the path, under `targetDir`
  # (relative to $HOME, "" for $HOME itself).
  mkLinks = optionName: targetDir: paths:
    lib.listToAttrs (map (path: {
        name = "${targetDir}${baseNameOf path}";
        value.source = config.lib.file.mkOutOfStoreSymlink (toLivePath optionName path);
      })
      paths);

  mkLinkOption = target:
    lib.mkOption {
      type = lib.types.listOf lib.types.path;
      default = [];
      example = lib.literalExpression "[./nvim ./kitty]";
      description = ''
        Directories (path literals inside this flake) to link into ${target} as
        out-of-store symlinks pointing at the live checkout.
      '';
    };
in {
  # Usage, from any home-manager module:
  #
  #   linkInDotConfig = [./nvim];  # ~/.config/nvim -> <flakeDir>/<this module's dir>/nvim
  #   linkInHome = [./.tmux];      # ~/.tmux        -> <flakeDir>/<this module's dir>/.tmux
  #
  # Modules can each set their own list; home-manager concatenates them.
  options.linkInDotConfig = mkLinkOption "~/.config";
  options.linkInHome = mkLinkOption "~";

  config.home.file = lib.mkMerge [
    (mkLinks "linkInDotConfig" ".config/" config.linkInDotConfig)
    (mkLinks "linkInHome" "" config.linkInHome)
  ];
}
