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

  # `links` maps a destination to a source path literal, as `home.file` /
  # `xdg.configFile` entries.
  mkLinks = optionName: links:
    lib.mapAttrs (_dest: path: {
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
  #   linkInDotConfig.nvim = ./nvim;           # <xdg.configHome>/nvim -> <flakeDir>/<this module's dir>/nvim
  #   linkInHome.".claude/hooks" = ./hooks;    # ~/.claude/hooks -> <flakeDir>/<this module's dir>/hooks
  #
  # Modules can each add their own entries; home-manager merges the attrsets.
  options.linkInDotConfig = mkLinkOption "xdg.configHome (~/.config by default)";
  options.linkInHome = mkLinkOption "~";

  # xdg.configFile resolves the config directory (xdg.configHome) for us.
  config.xdg.configFile = mkLinks "linkInDotConfig" config.linkInDotConfig;
  config.home.file = mkLinks "linkInHome" config.linkInHome;
}
