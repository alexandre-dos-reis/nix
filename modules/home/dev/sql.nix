{pkgs, ...}: {
  home.packages = with pkgs; [
    lazysql
    pgweb
    postgresql # needed for psql
    tbls
  ];
}
