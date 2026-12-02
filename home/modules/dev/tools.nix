# Build tools, task runners and misc developer utilities.
{pkgs, ...}: {
  home.packages = with pkgs; [
    cmake
    codecrafters-cli
    gnumake
    go-task
    just
    tokei # Stats about code
    websocat
    woff2
    (python3.withPackages (ps: [ps.fonttools]))
  ];
}
