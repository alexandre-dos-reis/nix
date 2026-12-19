{
  services.printing = {
    enable = true;
    # Its implicitclass queues never found the Epson ("NO_DEST_FOUND") and stopped
    # with jobs stuck; the queue declared below talks to the printer directly.
    browsed.enable = false;
  };

  # Driverless (IPP Everywhere): CUPS reads the printer's capabilities itself.
  # ensure-printers runs at activation and fails if the printer is off then.
  hardware.printers = {
    ensurePrinters = [
      {
        # The name CUPS derives from the printer's mDNS service: print dialogs
        # then hide the discovered duplicate behind this queue.
        name = "EPSON_ET_2860_Series";
        deviceUri = "ipp://EPSONE15E33.local/ipp/print";
        model = "everywhere";
      }
    ];
    ensureDefaultPrinter = "EPSON_ET_2860_Series";
  };

  # Printer and job manager; its applet (started in hyprland.lua) notifies
  # when a job starts, completes or fails.
  programs.system-config-printer.enable = true;
  services.system-config-printer.enable = true;

  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };
}
