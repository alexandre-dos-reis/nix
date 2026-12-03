{pkgs, ...}: {
  home.packages = with pkgs; [
    k9s
    lazydocker
    # kubectl
  ];
}
