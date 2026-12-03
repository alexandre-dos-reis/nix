{
  pkgs,
  inputs,
  ...
}: {
  networking.hostName = "pangolin";

  # https://support.system76.com/articles/system76-software/#nixos
  hardware.system76.enableAll = true;
  services.power-profiles-daemon.enable = false;

  # Cosmic system76 desktop, next to GNOME (../common/gnome.nix).
  services.desktopManager.cosmic.enable = true;
  # services.displayManager.cosmic-greeter.enable = true;

  # Enable keyring PAM on start
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
  security.pam.services.gdm.enableGnomeKeyring = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [4321];
  };

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  hardware.sane.extraBackends = [pkgs.epsonscan2];

  # Install firefox.
  programs.firefox.enable = true;

  environment.systemPackages = with pkgs; [
    google-chrome
    slack
    dig
    usbutils
    pciutils
    pavucontrol
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    kooha
  ];

  services.logind.settings.Login = {
    HandleLidSwitchDocked = "ignore";
  };

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.05"; # Did you read the comment?
}
