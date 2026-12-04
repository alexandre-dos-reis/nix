# Everyday command-line tools (several are used by ./_aliases.nix).
{pkgs, ...}: {
  # cht.sh helper, used by the `cs` alias (see constants.nix).
  home.file."bin/cht.sh".source = ./bin/cht.sh;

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
