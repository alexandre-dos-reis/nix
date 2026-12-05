{pkgs, ...}: {
  networking.hostName = "pangolin";

  # https://support.system76.com/articles/system76-software/#nixos
  hardware.system76.enableAll = true;
  services.power-profiles-daemon.enable = false;

  # Enable keyring PAM on start
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.login.enableGnomeKeyring = true;
  security.pam.services.gdm.enableGnomeKeyring = true;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [4321];
  };

  # Early KMS: load amdgpu in the initrd so the boot console switches to the
  # native 2560x1600 right away, instead of the firmware's low-res framebuffer
  # (huge text) until just before GDM.
  boot.initrd.kernelModules = ["amdgpu"];

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  hardware.sane.extraBackends = [pkgs.epsonscan2];

  # Install firefox.
  programs.firefox.enable = true;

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
