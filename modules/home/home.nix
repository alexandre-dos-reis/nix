{
  inputs,
  config,
  ...
}: let
  user = import ./user.nix;
in {
  # Shared by every host. Each host then imports the categories it needs from
  # `homeModules` in flake.nix.
  imports = [
    ./apps.nix
  ];

  # nixpkgs.config.allowUnfree = true;
  nix.nixPath = ["nixpkgs=${inputs.nixpkgs}"];

  xdg.enable = true;

  programs.home-manager.enable = true;

  fonts.fontconfig.enable = true;

  home = {
    stateVersion = "23.11"; # https://nixos.wiki/wiki/FAQ/When_do_I_update_stateVersion
    homeDirectory = "/home/${config.home.username}";
    # Modules that support it keep their files under ~/.config and friends.
    preferXdgDirectories = true;

    sessionVariables = {
      EDITOR = user.editor;
      TERMINAL_BG = user.colors.background;
      CAROOT = "${config.home.homeDirectory}/.local/share/mkcert";
    };

    # https://mipmip.github.io/home-manager-option-search/?query=keyboard
    # https://dev.to/tallesl/change-caps-lock-to-ctrl-3c4
    # https://www.reddit.com/r/NixOS/comments/trkfyz/overriding_configurationnix_with_homemanager/
    keyboard.layout = "us";
  };
}
