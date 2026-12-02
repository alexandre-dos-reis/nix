{
  pkgs,
  pkgs-unstable,
  inputs,
  ...
}: {
  home.packages = with pkgs; [
    # nix helpers
    nix-inspect # inspect flake in a nice interface
    nixos-rebuild
    pkgs-unstable.devenv

    # fonts
    maple-mono.NF-unhinted

    # system utils
    dust
    btop
    fastfetch # better neofetch
    gnumake
    cmake
    gnupg
    bat
    jq
    yq
    wget
    sqlite
    zip
    unzip
    age
    eza
    fd
    fzf
    pandoc
    ripgrep
    tree
    unrar
    go-task
    websocat
    just
    codecrafters-cli
    brotli
    gzip
    nmap
    openssl

    # tui
    ranger
    tuios

    # code
    # claude-code: installed by home/modules/dev/claude-code.nix
    pi-coding-agent
    # pkgs-unstable.t3code

    pkgs-unstable.herdr
    pkgs-unstable.herdr-desktop
    jujutsu # Alternative to git, use with `jj`
    tokei # Stats about code
    woff2
    (python3.withPackages
      (ps: [ps.fonttools]))

    # git
    tig
    lazygit
    gh # github cli
    gh-dash
    # one git worktree per agent, pinned by the `wt` flake input
    (runCommandLocal "wt" {} "install -Dm755 ${inputs.wt}/dist/wt $out/bin/wt")
    # sops
    # ssh-to-age

    # Keyboard
    qmk
    qmk_hid

    # SQL
    postgresql # needed for psql
    tbls
    lazysql
    pgweb

    # containers
    lazydocker
    # kubectl
    k9s

    # Gui Apps
    vlc
    libreoffice
    blender
    audacity
    deluge
    google-chrome
  ];

  # wt's fish completions, generated in its repo from the same config as the
  # script itself
  home.file.".config/fish/completions/wt.fish".source = "${inputs.wt}/dist/wt.fish";
}
