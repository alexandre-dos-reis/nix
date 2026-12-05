{
  # Input method that applies ./xcompose.nix. fcitx5 rather than ibus: Chrome on
  # native Wayland only talks to the compositor's input method (it runs with
  # --enable-wayland-ime), and ibus speaks no input-method-v2, which Hyprland uses.
  # No GTK_IM_MODULE/QT_IM_MODULE: under Wayland, fcitx5 wants them unset.
  i18n.inputMethod = {
    enable = true;
    type = "fcitx5";
    fcitx5.waylandFrontend = true;
  };
}
