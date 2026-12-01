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
}
