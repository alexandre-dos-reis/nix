# GUI applications, shared by every host (GNOME and hyprland alike).
{pkgs, ...}: {
  home.packages = with pkgs; [
    audacity
    blender
    deluge
    brave
    google-chrome
    libreoffice
    vlc
  ];
}
