{
  # Google Chrome reads these policies from /etc/opt/chrome/policies/managed:
  # a minimal UI, as close to Zen as Chrome allows (it can't hide its toolbar).
  # Vertical tabs are turned on by hand: right-click the tab strip.
  programs.chromium = {
    enable = true;
    extraOpts = {
      BookmarkBarEnabled = false;
      ShowHomeButton = false;
      ShowCastIconInToolbar = false;
      NewTabPageLocation = "about:blank";
      LensOverlaySettings = 1; # 1 = disabled: no Lens icon in the address bar
      GeminiSettings = 1; # 1 = disabled: no Gemini button
      AIModeSettings = 1; # 1 = disabled: no "AI Mode" button in the address bar
      # Extensions stay reachable from the puzzle icon, not pinned in the toolbar.
      ExtensionSettings = builtins.listToAttrs (map (id: {
          name = id;
          value.toolbar_pin = "force_unpinned";
        }) [
          "cfhdojbkjhnklbpkdaibdccddilifddb"
          "bfbmjmiodbnnpllbbbfblcplfjjepjdn"
          "bhlhnicpbhignbdhedgjhgdocnmhomnp"
          "fiegdmejfepffgpnejdinekhfieaogmj"
          "fmkadmapgofadopljbjfkapdkoienihi" # React Developer Tools
          "fcoeoabgfenejglbffodgkkbkcdhcgfn" # Claude
        ]);
    };
  };
}
