# Shared by every host: nix, nh, boot, network, locale, audio and the main user.
{pkgs, ...}: {
  nix.settings.experimental-features = ["nix-command" "flakes"];
  nix.settings.trusted-users = ["@wheel"];
  programs.nix-ld.enable = true;

  # System-level nh cleanup: runs as root and cleans the *system* profile
  # (/nix/var/nix/profiles/system). The home-manager programs.nh.clean only
  # cleans the user profile, so without this, system generations pile up.
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.extraArgs = "--keep 10 --keep-since 0";
  };

  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.networkmanager.enable = true;
  # Lets the Caddy from ./caddy.nix, which runs as alex, bind :443/:80 without root.
  boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 0;

  time.timeZone = "Europe/Paris";

  # System language in English, formats (numbers/dates/currency...) in French.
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

  # Sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # JACK clients (Ardour) go through PipeWire, sharing the card with the desktop.
    jack.enable = true;
    # Follow the stream's rate (Ardour sessions at 96 kHz) instead of resampling to 48 kHz.
    extraConfig.pipewire."92-sample-rates"."context.properties"."default.clock.allowed-rates" = [44100 48000 88200 96000];
    # Never suspend microphones: waking an idle ALSA source eats the start of
    # each push-to-talk take (e.g. Claude Code's /voice cuts the first words).
    wireplumber.extraConfig."51-no-mic-suspend" = {
      "monitor.alsa.rules" = [
        {
          matches = [{"node.name" = "~alsa_input.*";}];
          actions.update-props."session.suspend-timeout-seconds" = 0;
        }
      ];
    };
  };

  # Don't forget to set a password with ‘passwd’.
  users.users.alex = {
    isNormalUser = true;
    description = "main user";
    # "input" lets wayle read the keyboard LEDs for its caps/num-lock OSD.
    extraGroups = ["networkmanager" "wheel" "audio" "video" "input" "rex"];
  };

  environment.systemPackages = with pkgs; [vim git];
}
