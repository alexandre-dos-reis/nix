{
  # French accents on Right Alt, on top of the shared keyd config (../keyd.nix).
  # keyd types them as unicode, i.e. `<Cancel>` + hex sequences that ./xcompose.nix
  # turns back into characters, through the input method (./fcitx5.nix).
  services.keyd.keyboards.default = {
    settings.main.rightalt = "layer(french)";
    extraConfig = ''
          [french]
          f = æ
          ; = œ
          c = ç
          a = à
          g = â
          w = è
          r = é
          e = ê
          d = ë
          i = î
          l = ï
          o = ô
          u = ù
          j = û
          k = ü
          y = ÿ
          s = €

          [french+shift]
          f = Æ
          ; = Œ
          c = Ç
          a = À
          h = Â
          w = È
          r = É
          d = Ë
          e = Ê
          i = Î
          l = Ï
          o = Ô
          u = Ù
          j = Û
          k = Ü
          y = Ÿ
    '';
  };
}
