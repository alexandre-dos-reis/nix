{
  # Brave reads its policies from /etc/brave/policies/managed, which
  # programs.chromium doesn't write to (it covers Chromium and Google Chrome only).
  environment.etc."brave/policies/managed/extra.json".text = builtins.toJSON {
    BookmarkBarEnabled = false;
    ShowHomeButton = false;
    NewTabPageLocation = "about:blank";
    BraveRewardsDisabled = true;
    BraveWalletDisabled = true;
    BraveVPNDisabled = true;
    BraveNewsDisabled = true;
    BraveTalkDisabled = true;
    BraveAIChatEnabled = false; # Leo
    ExtensionSettings."nngceckbapebfimnlniiiahkandclblb" = {
      # Bitwarden
      installation_mode = "force_installed";
      update_url = "https://clients2.google.com/service/update2/crx";
      toolbar_pin = "force_pinned";
    };
  };
}
