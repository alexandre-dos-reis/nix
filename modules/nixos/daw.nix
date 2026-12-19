# Everything DAW: Ardour, its plugins and the audio side.
{pkgs, ...}: {
  environment.systemPackages = with pkgs; [
    # Ardour alone gets PipeWire's libjack, which is what `pw-jack` does:
    # services.pipewire.jack.enable is deprecated, it set it for every app.
    (symlinkJoin {
      name = "ardour";
      paths = [ardour];
      nativeBuildInputs = [makeWrapper];
      postBuild = ''
        for bin in $out/bin/ardour*; do
          wrapProgram "$bin" --prefix LD_LIBRARY_PATH : ${pipewire.jack}/lib
        done
      '';
    })
    # LV2 plugins for Ardour: x42-dpl (limiter), loudness meters...
    x42-plugins
  ];

  # Ardour looks for LV2 plugins in ~/.lv2 but not in the system profile, and
  # LV2_PATH does not reach apps started by Hyprland.
  home-manager.users.alex = {config, ...}: {
    home.file.".lv2".source = config.lib.file.mkOutOfStoreSymlink "/run/current-system/sw/lib/lv2";
  };

  services.pipewire = {
    # Follow the stream's rate (Ardour sessions at 96 kHz) instead of resampling to 48 kHz.
    extraConfig.pipewire."92-sample-rates"."context.properties"."default.clock.allowed-rates" = [44100 48000 88200 96000];
  };
}
