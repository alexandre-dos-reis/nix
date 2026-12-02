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
    ./rex.nix
    ./ghostty.nix
    ./atuin.nix
    ./npm.nix
    ./git.nix
    ./ssh.nix
    ./oh-my-posh
    ./zed.nix
    ./yazi
  ]
  # phoenix runs GNOME, not hyprland — rofi and wayle (bar/osd/notifications)
  # only make sense alongside it, same as hyprshot/hyprpaper below.
  ++ lib.optional (host.hostname != "phoenix") ./hyprland.nix
  ++ lib.optional (host.hostname != "phoenix") ./rofi.nix
  ++ lib.optional (host.hostname != "phoenix") ./wayle.nix
  ++ lib.optional (host.hostname == "phoenix") ./mise.nix;
}
