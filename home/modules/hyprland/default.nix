# Only for hosts running hyprland: rofi and wayle (bar/osd/notifications) make
# no sense without it.
{
  imports = [
    ./hyprland.nix
    ./rofi.nix
    ./wayle.nix
  ];
}
