{
  # US layout + French accents on AltGr (AltGr+Shift for capitals),
  # Caps Lock as Control and Control+' as Escape. Replaces keyd.
  # Done in XKB rather than keyd's unicode output: that one goes through XCompose,
  # which Chrome on native Wayland ignores (it only reaches ibus through XWayland).
  services.xserver.xkb = {
    layout = "usfr";
    options = "ctrl:nocaps"; # keep in sync with kb_options in hyprland.lua
    extraLayouts.usfr = {
      description = "English (US, French accents on AltGr)";
      languages = ["eng" "fra"];
      symbolsFile = builtins.toFile "usfr" ''
        xkb_symbols "basic" {
          include "us(basic)"
          include "level3(ralt_switch)"
          name[Group1] = "English (US, French accents on AltGr)";

          key <AC01> { [ a, A, agrave, Agrave ] };
          key <AC02> { [ s, S, EuroSign, EuroSign ] };
          key <AC03> { [ d, D, ediaeresis, Ediaeresis ] };
          key <AC04> { [ f, F, ae, AE ] };
          key <AC05> { [ g, G, acircumflex, Acircumflex ] };
          key <AC07> { [ j, J, ucircumflex, Ucircumflex ] };
          key <AC08> { [ k, K, udiaeresis, Udiaeresis ] };
          key <AC09> { [ l, L, idiaeresis, Idiaeresis ] };
          key <AC10> { [ semicolon, colon, oe, OE ] };
          key <AD02> { [ w, W, egrave, Egrave ] };
          key <AD03> { [ e, E, ecircumflex, Ecircumflex ] };
          key <AD04> { [ r, R, eacute, Eacute ] };
          key <AD06> { [ y, Y, ydiaeresis, Ydiaeresis ] };
          key <AD07> { [ u, U, ugrave, Ugrave ] };
          key <AD08> { [ i, I, icircumflex, Icircumflex ] };
          key <AD09> { [ o, O, ocircumflex, Ocircumflex ] };
          key <AB03> { [ c, C, ccedilla, Ccedilla ] };

          // Control+' = Escape (Control is consumed, so apps see a bare Escape).
          key <AC11> {
            type = "EIGHT_LEVEL_BY_CTRL",
            [ apostrophe, quotedbl, apostrophe, quotedbl, Escape, Escape, Escape, Escape ]
          };
        };
      '';
    };
  };
}
