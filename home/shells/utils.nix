# Archives, crypto, network and conversion utilities.
{pkgs, ...}: {
  home.packages = with pkgs; [
    age
    brotli
    gnupg
    gzip
    nmap
    openssl
    pandoc
    sqlite
    unrar
    unzip
    wget
    zip
  ];
}
