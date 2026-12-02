{
  imports = [
    ./fish
    ./nushell
    ./oh-my-posh
    ./atuin.nix
    ./yazi
  ];

  # cht.sh helper, used by the `cs` alias (see constants.nix).
  home.file."bin/cht.sh".source = ./bin/cht.sh;
}
