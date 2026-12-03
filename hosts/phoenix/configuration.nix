# MacBook Pro (15", mid-2012): Ivy Bridge i7, Intel HD 4000, BCM4331 wifi.
# Deliberately minimal -- this host exists to carry home/alex, not to mirror
# pangolin's system tweaks.
{pkgs, ...}: {
  imports = [
    ./hardware-configuration.nix
    ../pangolin/rex.nix
    ../common/caddy.nix
    ./hosts.nix
  ];

  nix.settings.experimental-features = ["nix-command" "flakes"];
  nix.settings.trusted-users = ["@wheel"];

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "phoenix";
  networking.networkmanager.enable = true;
  # Lets the Caddy from ../common/caddy.nix, which runs as alex, bind :443/:80 without
  # root -- pangolin sets this too, and caddy.nix assumes it everywhere it's
  # imported.
  boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 0;
  # BCM4331 is driven by b43, which needs the unfree Broadcom blob extracted
  # from Broadcom's own driver -- without this there is no wifi interface.
  networking.enableB43Firmware = true;

  time.timeZone = "Europe/Paris";

  # Keep the system language in English, but generate fr_FR.UTF-8 so GNOME's
  # per-user "Formats" region setting (numbers/dates/currency/etc. in French)
  # actually resolves instead of silently falling back with a locale warning.
  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "fr_FR.UTF-8";
    LC_IDENTIFICATION = "fr_FR.UTF-8";
    LC_MEASUREMENT = "fr_FR.UTF-8";
    LC_MONETARY = "fr_FR.UTF-8";
    LC_NAME = "fr_FR.UTF-8";
    LC_NUMERIC = "fr_FR.UTF-8";
    LC_PAPER = "fr_FR.UTF-8";
    LC_TELEPHONE = "fr_FR.UTF-8";
    LC_TIME = "fr_FR.UTF-8";
  };
  i18n.supportedLocales = [
    "en_US.UTF-8/UTF-8"
    "fr_FR.UTF-8/UTF-8"
  ];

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

  # Swap caps lock for ctrl. Plain remap, not pangolin's capslock-as-layer
  # setup (no french accent layer / xcompose here).
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = ["*"];
      settings.main.capslock = "leftcontrol";
    };
  };

  users.users.alex = {
    isNormalUser = true;
    description = "main user";
    extraGroups = ["networkmanager" "wheel" "audio" "video" "input" "rex"];
  };

  programs.nix-ld.enable = true;

  environment.systemPackages = with pkgs; [vim git];

  system.stateVersion = "26.05";
}
