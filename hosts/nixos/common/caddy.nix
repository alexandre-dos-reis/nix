{
  pkgs,
  users,
  ...
}: {
  # Caddy for local development, as a *user* service rather than `services.caddy`.
  #
  # This machine runs local proxies in front of development stacks: one process
  # owning :443 and terminating TLS, with per-project proxies behind it on unix
  # sockets. Nothing here knows about any particular project — it provides the
  # binary, a supervised process, and a config directory to drop files into.
  #
  # ## Why not `services.caddy`
  #
  # A system service runs as the `caddy` user, and three things follow that are
  # each a reason on their own:
  #
  #  - It could not reach the sockets. Per-project proxies run as me and bind
  #    under $XDG_RUNTIME_DIR, which is mode 0700 and mine — another user cannot
  #    even traverse it. Caddy's sockets are also created mode 0200, so sharing
  #    the directory would not be enough either; every project would additionally
  #    have to bind with an explicit `|0660` and share a group.
  #  - It would mint certificates from a different authority. Caddy's local CA
  #    lives in its data directory, so a system service's CA is under
  #    /var/lib/caddy — not the one this machine already trusts
  #    (`pangolin/certificates/caddy.pem`, taken from my own data directory).
  #    Switching would mean re-exporting that root and two rebuilds, since it
  #    does not exist until Caddy has run once.
  #  - It buys nothing in exchange. `linger` below is what makes a user service
  #    start at boot and survive logout, which is the only thing a system service
  #    was wanted for.
  environment.systemPackages = [pkgs.caddy];

  systemd.user.services.caddy = {
    description = "Caddy (local development reverse proxy)";
    wantedBy = ["default.target"];
    after = ["network.target"];

    # The config is deliberately not a store path: projects add themselves by
    # writing into conf.d, and a missing or empty glob is only a warning, so the
    # service comes up cleanly on a machine where nothing has registered yet.
    preStart = ''
      mkdir -p "$HOME/.config/caddy/conf.d"
      [ -e "$HOME/.config/caddy/Caddyfile" ] || cat > "$HOME/.config/caddy/Caddyfile" <<'EOF'
      # Managed by hand; projects register themselves in conf.d.
      {
      	admin localhost:2019
      }
      import conf.d/*.caddy
      EOF
    '';

    serviceConfig = {
      ExecStart = "${pkgs.caddy}/bin/caddy run --config %h/.config/caddy/Caddyfile";
      # `caddy reload` talks to the admin API, so this needs no privilege and
      # drops no connections.
      ExecReload = "${pkgs.caddy}/bin/caddy reload --config %h/.config/caddy/Caddyfile";
      Restart = "on-failure";
      RestartSec = 5;
    };
  };

  # Without lingering a user manager starts at first login and stops at the last
  # logout, which is not "set and forget" — it is "set, and lose it on reboot".
  # This is what makes the service above start at boot with no session.
  users.users = builtins.listToAttrs (map (u: {
      name = u.username;
      value = {linger = true;};
    })
    users);

  # Binding :443 as a user rather than root is already handled by
  # `boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 0` in
  # configuration.nix.

  # Wildcard resolution for development domains, which is the piece /etc/hosts
  # cannot provide: it has no wildcards, so every hostname is enumerated by hand
  # in `pangolin/hosts.nix`. With this on, an arbitrary subdomain resolves with
  # no entry anywhere — an `address=/domain/` match applies at any depth — and
  # most of that list becomes unnecessary.
  #
  # Left off because it changes name resolution for the whole machine, and
  # because it shadows those domains entirely: one that later has to resolve for
  # real no longer would.
  #
  # services.dnsmasq = {
  #   enable = true;
  #   resolveLocalQueries = true;
  #   settings.address = [
  #     "/everywhere-app.dev/127.0.0.1"
  #     "/everywhere-jobs.dev/127.0.0.1"
  #     "/boudous-et-cie.dev/127.0.0.1"
  #     "/reconature.dev/127.0.0.1"
  #     "/dev.eurorack-3d.com/127.0.0.1"
  #   ];
  # };
}
