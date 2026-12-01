{
  lib,
  host,
  ...
}: {
  imports = [
    ./fish
    ./nushell
    ./neovim.nix
    ./vim
    ./nh.nix
    ./ghostty.nix
    ./atuin.nix
    ./npm.nix
    ./git.nix
    ./ssh.nix
    # ./mise.nix
    ./oh-my-posh
    ./zed.nix
    ./yazi
    ./rofi.nix
    ./wayle.nix
  ]
  # phoenix runs GNOME; without this it would still build hyprshot, hyprpaper
  # and friends.
  ++ lib.optional (host.hostname != "phoenix") ./hyprland.nix;
}
