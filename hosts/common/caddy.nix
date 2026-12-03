{lib, ...}: {
  # Caddy for local development: one process owning :443 and terminating TLS in
  # front of every project's stack. It holds no site of anyone's — a project
  # pushes its sites as routes through the admin API, each tagged with an `@id`
  # of its own prefix (`ea:<host>`), into `/config/apps/http/servers/dev`, which
  # makes the server's name part of the contract.
  services.caddy = {
    enable = true;

    # As me rather than the module's `caddy` user: per-project proxies bind
    # sockets under my $XDG_RUNTIME_DIR, and the local CA the machine already
    # trusts (`pangolin/certificates/caddy.pem`) is the one in my data
    # directory. Binding :443 unprivileged is `ip_unprivileged_port_start = 0`
    # in configuration.nix.
    user = "alex";
    group = "users";
    dataDir = "/home/alex/.local/share/caddy";

    # The routes projects pushed survive a restart: Caddy starts from its last
    # autosave rather than from `settings`. The trade: a change to `settings`
    # reaches it through `enableReload`, which loads `settings` alone — so the
    # projects' routes go once, and each pushes them again (`ea caddy reload`).
    resume = true;
    enableReload = true;

    settings = {
      admin.listen = "localhost:2019";
      # One listener, on loopback, and the machine's choice: a site binding an
      # address of its own would get a listener of its own, and 127.0.0.1:443
      # would take every local connection from the others.
      apps.http.servers.dev.listen = ["127.0.0.1:443"];
      # Every site signed by the local CA; no project brings a certificate.
      apps.tls.automation.policies = [{issuers = [{module = "internal";}];}];
    };
  };

  # The module hides /home; this Caddy runs as me and reads its own files there.
  systemd.services.caddy.serviceConfig.ProtectHome = lib.mkForce false;

  # Where a project finds the admin API, so none hardcodes it. A port rather
  # than a socket, which is a deliberate loosening: anything that can open a
  # local TCP connection can rewrite this Caddy's whole configuration — the same
  # trust boundary as the processes it proxies, on a single-user machine.
  environment.variables.CADDY_ADMIN = "localhost:2019";
}
