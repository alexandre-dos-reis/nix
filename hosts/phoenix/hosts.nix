{
  services.dnsmasq = {
    enable = true;

    # What makes these queries reach dnsmasq at all: it puts 127.0.0.1 in
    # /etc/resolv.conf and takes its own upstreams from
    # /etc/dnsmasq-resolv.conf, which resolvconf keeps current from
    # NetworkManager — so everything it does not answer is still forwarded
    # wherever the network says.
    resolveLocalQueries = true;

    settings.address = [
      "/boudous-et-cie.dev/127.0.0.1"
      # "/homelab/10.5.0.200" # the cluster, when it is wanted
    ];
  };

  # The machine-wide mkcert CA (../../modules/nixos/caddy.nix), so Chrome trusts it --
  # Chrome on Linux reads the system trust store, not the per-user NSS db that
  # Firefox uses, so mkcert's own `-install` isn't enough here.
  #
  # NOTE: For mkcert generate run:
  # - mkcert -install in ~/.local/share/mkcert
  # It will generate a public and private root certificate authority keys.
  # - import the rootCa here, don't `git add` the rootCA-key.pem file,
  # it's the private key !
  security.pki.certificateFiles = [
    ./certificates/rootCA.pem
  ];
}
