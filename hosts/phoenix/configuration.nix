# MacBook Pro (15", mid-2012): Ivy Bridge i7, Intel HD 4000, BCM4331 wifi.
# Deliberately minimal -- this host exists to carry modules/home/, not to mirror
# pangolin's system tweaks. GNOME (../../modules/nixos/gnome.nix) is what the installer
# set up and the HD 4000 is the only GPU, so it stays the known-good session.
{
  networking.hostName = "phoenix";
  # BCM4331 is driven by b43, which needs the unfree Broadcom blob extracted
  # from Broadcom's own driver -- without this there is no wifi interface.
  networking.enableB43Firmware = true;

  # Generate fr_FR.UTF-8 so GNOME's per-user "Formats" region setting actually
  # resolves instead of silently falling back with a locale warning.
  i18n.supportedLocales = [
    "en_US.UTF-8/UTF-8"
    "fr_FR.UTF-8/UTF-8"
  ];

  # Swap caps lock for ctrl. Plain remap, not pangolin's capslock-as-layer
  # setup (no french accent layer / xcompose here).
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = ["*"];
      settings.main.capslock = "leftcontrol";
    };
  };

  system.stateVersion = "26.05";
}
