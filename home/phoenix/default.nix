# Runs GNOME, not hyprland: no ../modules/hyprland (rofi, wayle...).
{
  imports = [
    ../modules/home.nix
    ../modules/shells
    ../modules/terminals
    ../modules/editors
    ../modules/dev
    ../modules/dev/mise.nix
  ];
}
