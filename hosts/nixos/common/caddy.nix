{pkgs, ...}: {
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
  users.users.alex.linger = true;

  # Binding :443 as a user rather than root is already handled by
  # `boot.kernel.sysctl."net.ipv4.ip_unprivileged_port_start" = 0` in
  # configuration.nix.

  # Wildcard resolution for the development domains is dnsmasq's, in
  # `pangolin/hosts.nix` — a hostname per worktree is the reason it is on.

  # Where a project finds this Caddy, so none of them hardcodes either answer.
  # `CADDY_ADMIN` is the admin API's address and `CADDYFILE` the config it runs:
  # a project writes its sites into the conf.d beside that file and then asks
  # for a reload — `caddy reload --config "$CADDYFILE" --address "$CADDY_ADMIN"`
  # — which is a plain API call needing no privilege and dropping no
  # connections.
  #
  # A port rather than a unix socket, which is a deliberate loosening: anything
  # that can open a local TCP connection can rewrite this Caddy's whole
  # configuration. On a single-user development machine that is the same trust
  # boundary as the processes it proxies; a socket with a group and `|0220` is
  # what tightens it if that stops being true.
  #
  # `environment.variables` rather than `sessionVariables`: these are written to
  # /etc/set-environment, which the shells source, so `$HOME` is expanded by the
  # shell. pam_env has no such expansion.
  environment.variables = {
    CADDY_ADMIN = "localhost:2019";
    CADDYFILE = "$HOME/.config/caddy/Caddyfile";
  };
}
