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

  # `links` maps a destination (relative to `targetDir`) to a source path
  # literal. `targetDir` is relative to $HOME ("" for $HOME itself).
  mkLinks = optionName: targetDir: links:
    lib.mapAttrs' (dest: path:
      lib.nameValuePair "${targetDir}${dest}" {
        source = config.lib.file.mkOutOfStoreSymlink (toLivePath optionName path);
      })
    links;

  mkLinkOption = target:
    lib.mkOption {
      type = lib.types.attrsOf lib.types.path;
      default = {};
      example = lib.literalExpression ''{ nvim = ./nvim; "a/b" = ./c; }'';
      description = ''
        Destinations (relative to ${target}) mapped to directories (path literals
        inside this flake), linked as out-of-store symlinks pointing at the live
        checkout.
      '';
    };
in {
  # Usage, from any home-manager module (destination = source):
  #
  #   linkInDotConfig.nvim = ./nvim;           # ~/.config/nvim  -> <flakeDir>/<this module's dir>/nvim
  #   linkInHome.".claude/hooks" = ./hooks;    # ~/.claude/hooks -> <flakeDir>/<this module's dir>/hooks
  #
  # Modules can each add their own entries; home-manager merges the attrsets.
  options.linkInDotConfig = mkLinkOption "~/.config";
  options.linkInHome = mkLinkOption "~";

  config.home.file = lib.mkMerge [
    (mkLinks "linkInDotConfig" ".config/" config.linkInDotConfig)
    (mkLinks "linkInHome" "" config.linkInHome)
  ];
}
