# Everyday command-line tools (several are used by ./aliases.nix).
{pkgs, ...}: {
  home.packages = with pkgs; [
    bat
    btop
    dust
    eza
    fastfetch # better neofetch
    fd
    fzf
    jq
    ranger
    ripgrep
    tree
    yq
  ];
}
