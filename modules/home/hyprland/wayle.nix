# Wayle replaces waybar (bar), swaync (notification daemon) and the volume /
# brightness OSD in one shell. It runs as a systemd user service hanging off
# wayland.systemd.target (graphical-session.target), which hyprland.lua's start
# hook brings up *after* dbus-update-activation-environment, so unlike hyprpaper
# it gets WAYLAND_DISPLAY and needs no exec_cmd of its own.
#
# config.toml is generated from `settings` below, so it lands in the store
# read-only: the settings GUI (`wayle panel settings`) writes its edits to
# ~/.config/wayle/runtime.toml instead. To fold a GUI session back in here:
#   cd ~/.config/wayle && nix-instantiate --eval --expr \
#     '(builtins.fromTOML (builtins.readFile ./config.toml)) // (builtins.fromTOML (builtins.readFile ./runtime.toml))' | nixfmt
# then delete runtime.toml so it stops shadowing this file.
#
# `nh os switch` rewrites config.toml but leaves the running unit on the old
# one — follow it with `systemctl --user restart wayle`.
{
  lib,
  pkgs,
  osConfig,
  ...
}: let
  printer = osConfig.hardware.printers.ensureDefaultPrinter;
  printerUri = (lib.findFirst (p: p.name == printer) null osConfig.hardware.printers.ensurePrinters).deviceUri;
  printerHost = lib.head (builtins.match "[a-z]+://([^/:]+).*" printerUri);
  lpstat = lib.getExe' pkgs.cups "lpstat";
  ipptool = lib.getExe' pkgs.cups "ipptool";
  jq = lib.getExe pkgs.jq;

  # Get-Jobs as the user: anonymously, CUPS hides job-name (JobPrivateValues).
  # ipptool has no flag for requested attributes, hence a test file.
  getJobs = pkgs.writeText "get-jobs.test" ''
    {
      OPERATION Get-Jobs
      GROUP operation-attributes-tag
      ATTR charset attributes-charset utf-8
      ATTR naturalLanguage attributes-natural-language en
      ATTR uri printer-uri $uri
      ATTR name requesting-user-name $user
      ATTR keyword requested-attributes job-id,job-name,job-state,job-impressions-completed,time-at-creation
    }
  '';

  # Watched, not polled: one JSON line per event, from mDNS (the printer
  # appears or leaves) and from CUPS's D-Bus notifier (a job or queue changes;
  # system-config-printer's applet holds that subscription). dbus-monitor's
  # own NameAcquired signal triggers the first line.
  #
  # CUPS keeps an IPP queue "idle" while the printer is off, so mDNS tells:
  # on once its host resolves ("=", a bare "+" may be a stale cache entry),
  # off when its service leaves ("-"). shortcut: a printer unplugged rather
  # than switched off sends no goodbye, so it shows on until avahi's cache
  # expires; poll it with ipptool if that matters.
  #
  # `jobs` is the pending jobs' count, `list` each file and its state grouped
  # by printer (the tooltip), under why the default printer can't print.
  printerStatus = ''
    # wayle only kills this shell when it stops the module: its event sources
    # die with it (pdeathsig) and feed this shell's loop through a fifo.
    fifo=$(mktemp -u) && mkfifo "$fifo" || exit 1
    ${setpriv} --pdeathsig KILL ${lib.getExe' pkgs.avahi "avahi-browse"} -r -p _ipp._tcp >"$fifo" 2>/dev/null &
    ${setpriv} --pdeathsig KILL ${lib.getExe' pkgs.dbus "dbus-monitor"} --system "type='signal',interface='org.cups.cupsd.Notifier'" >"$fifo" 2>/dev/null &
    exec 3<"$fifo"
    rm "$fifo"
    svc="" on=""
    while IFS= read -r l <&3; do
      case $l in
        "=;"*";${printerHost};"*) on=1 svc=$(printf '%s' "$l" | cut -d';' -f4) ;;
        "-;"*) [ -n "$svc" ] && [ "$(printf '%s' "$l" | cut -d';' -f4)" = "$svc" ] && on="" ;;
        "signal "*) ;;
        *) continue ;;
      esac
      why=$(if [ -z "$on" ]; then echo "imprimante éteinte"
        elif ${lpstat} -p ${printer} | grep -q disabled; then echo "file arrêtée"; fi)
      ${printJobs}
    done
  '';
  setpriv = lib.getExe' pkgs.util-linux "setpriv";
  printJobs = ''
    for p in $(${lpstat} -e); do
      ${ipptool} -j "ipp://localhost/printers/$p" ${getJobs} \
        | ${jq} --arg p "$p" '{printer: $p, jobs: [.[] | select(."job-id")]}'
    done | ${jq} -cs --arg why "$why" '
      def state: {"3": "en attente", "4": "suspendue", "5": "en cours", "6": "bloquée"}[."job-state" | tostring] // "?";
      def line: "\(."time-at-creation" | strflocaltime("%d/%m %H:%M"))  \(."job-name") : \(state)"
        + (if ."job-impressions-completed" then ", \(."job-impressions-completed") pages" else "" end);
      {
          jobs: (map(.jobs[]) | length),
          alt: (if $why == "" then "ready" else "stopped" end),
          list: ([$why | select(. != "")] + map(.printer + "\n" + (if .jobs == [] then "    aucune impression" else .jobs | map("    " + line) | join("\n") end)) | join("\n"))
        }'
  '';
  user = import ../user.nix;
  colors = user.colors.palette;

  # The font waybar used to run at 16px/400. It left with waybar.nix, so the
  # bar has to bring it back itself or fontconfig silently falls back.
  barFont = "CaskaydiaMono Nerd Font";

  # Icon chips sit on the wallpaper-matching background rather than a lighter
  # elevated token, so they read as cut out of the bar instead of raised.
  iconBg = user.colors.background;

  # Icon and label turn red once usage reaches 80% (`above` is inclusive, >=).
  highUsage = [
    {
      above = 80;
      icon-color = "status-error";
      label-color = "status-error";
    }
  ];
in {
  home.packages = [pkgs.nerd-fonts.caskaydia-mono];

  # Icons the custom modules use, as `wayle icons install tabler …` converted
  # them (GTK's symbolic SVG format): `wayle icons sync` skips custom modules'
  # icon-map. Linked one by one, the rest of the folder stays wayle's; force
  # replaces the copies installed by hand.
  xdg.dataFile = lib.genAttrs ["tb-printer-symbolic.svg" "tb-printer-off-symbolic.svg"] (icon: {
    target = "wayle/icons/hicolor/scalable/actions/${icon}";
    source = ./_wayle-icons/${icon};
    force = true;
  });

  services.wayle = {
    enable = true;
    # Soft deps pulled in from the config: nothing extra while theme-provider
    # is "wayle" and the wallpaper engine is off (hyprpaper still owns that).
    autoInstallDependencies = true;

    settings = {
      general = {
        font-mono = barFont;
        font-sans = barFont;
      };

      bar = {
        bg = "bg-base";
        # Wayle has no px font size — label text is this multiplier off the
        # theme's base size. 0.8 lands near waybar's old 16px, and "normal"
        # matches the 400 weight it used instead of wayle's semibold default.
        button-icon-size = 0.8;
        button-label-padding = 0.6;
        button-label-size = 0.8;
        button-label-weight = "normal";
        button-gap = 1.65;
        button-variant = "basic";
        padding = 0.5;
        # "*" covers both eDP-1 and DP-3; a per-monitor layout would be an
        # extra entry with `extends = "*"`.
        layout = [
          {
            monitor = "*";
            show = true;
            left = ["dashboard" "ram" "cpu" "storage" "battery"];
            center = [];
            right = ["custom-printer" "bluetooth" "volume" "network" "weather" "notifications" "systray" "clock"];
          }
        ];
      };

      # Every module below paints its icon in the `accent` token on an `iconBg`
      # chip; the bar itself sits on `bg-base`, which styling.palette resolves
      # to that same color. mapAttrs folds those shared keys into each entry,
      # so a module only spells out what differs.
      modules =
        {
          # No print module in wayle: a watched custom one. The icon shows the
          # default printer's state (stopped = off or queue disabled, jobs won't go out), the label the pending
          # jobs. Custom modules can't own a dropdown (wayle's are hard-coded
          # Rust), so the jobs per printer go in the hover tooltip.
          custom = [
            {
              id = "printer";
              command = printerStatus;
              mode = "watch";
              restart-policy = "on-exit";
              format = "{{ jobs }}";
              tooltip-format = "{{ list }}";
              icon-map = {
                ready = "tb-printer-symbolic";
                stopped = "tb-printer-off-symbolic";
              };
              left-click = "system-config-printer";
              button-bg-color = iconBg;
              icon-bg-color = iconBg;
              icon-color = "accent";
              label-color = "accent";
            }
          ];
        }
        // lib.mapAttrs
        (_name: cfg:
          {
            button-bg-color = iconBg;
            icon-bg-color = iconBg;
            icon-color = "accent";
          }
          // cfg) {
          battery = {
            border-color = "accent";
            label-color = "accent";
            # `below` is inclusive (<=), so 19 means strictly under 20%.
            thresholds = [
              {
                below = 19;
                icon-color = "status-error";
                label-color = "status-error";
              }
            ];
          };
          bluetooth.label-color = "accent";
          clock = {
            format = "%H:%M";
            dropdown-show-seconds = false;
          };
          cpu = {
            label-color = "accent";
            thresholds = highUsage;
          };
          dashboard.border-color = "bg-elevated";
          network = {};
          notifications = {
            label-show = false;
            popup-position = "top-center";
          };
          ram = {
            label-color = "accent";
            thresholds = highUsage;
          };
          storage = {
            mount-point = "/";
            label-color = "accent";
            thresholds = highUsage;
          };
          # fcitx5's keyboard icon: the input method still runs, only its tray item is hidden.
          systray.blacklist = ["Fcitx"];
          volume.label-color = "accent";
          weather = {
            location = "Blèves";
            units = "metric";
          };
        };

      # Volume / brightness / caps-lock overlay, so the keybinds in
      # hyprland.lua get feedback without a separate swayosd.
      osd = {
        enabled = true;
        position = "bottom";
      };

      styling = {
        # Dropdowns and popovers, which don't follow bar.scale.
        scale = 0.9;
        theme-provider = "wayle";
        palette = {
          bg = user.colors.background;
          surface = colors.base03-hex;
          elevated = colors.base02-hex;
          fg = colors.base0-hex;
          fg-muted = colors.base01-hex;
          primary = colors.cyan500-hex;
          red = colors.red500-hex;
          yellow = colors.yellow500-hex;
          green = colors.green500-hex;
          blue = colors.blue500-hex;
        };
      };
    };
  };
}
