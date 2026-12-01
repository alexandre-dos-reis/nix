# MacBook Pro (15", mid-2012): Ivy Bridge i7, Intel HD 4000, BCM4331 wifi.
# Deliberately minimal -- this host exists to carry home/alex, not to mirror
# pangolin's system tweaks.
{pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ../pangolin/rex.nix
  ];

  nix.settings.experimental-features = ["nix-command" "flakes"];
  nix.settings.trusted-users = ["@wheel"];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "phoenix";
  networking.networkmanager.enable = true;
  # BCM4331 is driven by b43, which needs the unfree Broadcom blob extracted
  # from Broadcom's own driver -- without this there is no wifi interface.
  networking.enableB43Firmware = true;

  time.timeZone = "Europe/Paris";

  # GNOME is what the installer set up and the HD 4000 is the only GPU, so it
  # stays the known-good session.
  services.xserver.enable = true;
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  users.users.alex = {
    isNormalUser = true;
    description = "main user";
    extraGroups = ["networkmanager" "wheel" "audio" "video" "input" "rex"];
  };

  environment.systemPackages = with pkgs; [vim git];

  system.stateVersion = "26.05";
}
