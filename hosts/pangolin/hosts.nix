{
  # Wildcard resolution for the development domains, in place of the hostname
  # list this file used to hand /etc/hosts. `address=/<domain>/127.0.0.1`
  # answers the apex *and* every subdomain at any depth, so a new service — or
  # a worktree serving `<branch>.<app>.<domain>` — needs no entry here and no
  # rebuild. /etc/hosts could never do that: it has no wildcards, which is why
  # every name was enumerated by hand.
  #
  # It does shadow these domains entirely: one that later has to resolve for
  # real no longer would. They are development domains, and that is the trade.
  services.dnsmasq = {
    enable = true;

    # What makes these queries reach dnsmasq at all: it puts 127.0.0.1 in
    # /etc/resolv.conf and takes its own upstreams from
    # /etc/dnsmasq-resolv.conf, which resolvconf keeps current from
    # NetworkManager — so everything it does not answer is still forwarded
    # wherever the network says.
    resolveLocalQueries = true;

    settings.address = [
      "/everywhere-app.dev/127.0.0.1"
      "/everywhere-jobs.dev/127.0.0.1"
      "/ea.dev/127.0.0.1"
      "/ej.dev/127.0.0.1"
      "/dev.eurorack-3d.com/127.0.0.1"
      "/reconature.dev/127.0.0.1"
      "/boudous-et-cie.dev/127.0.0.1"
      # "/homelab/10.5.0.200" # the cluster, when it is wanted
    ];
  };

  # NOTE: For mkcert generate run:
  # - mkcert -install in ~/.local/share/mkcert
  # It will generate a public and private root certificate authority keys.
  # - import the rootCa here, don't `git add` the rootCA-key.pem file,
  # it's the private key !
  security.pki.certificateFiles = [
    ./certificates/rootCA.pem
    ./certificates/ea-rootCA.pem
    # coming from "/home/alex/.local/share/caddy/pki/authorities/local/root.crt"
    ./certificates/caddy.pem
  ];
}
