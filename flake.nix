{
  description = "My Nix config";
  # https://nixos-and-flakes.thiscute.world/other-usage-of-flakes/inputs
  inputs = {
    # Nix
    nixpkgs-unstable.url = "nixpkgs/nixos-unstable"; # We use unstable to get the lastest packages only.
    nixpkgs.url = "nixpkgs/nixos-26.11";
    # Make sure releases of home-manager matches nixpkgs
    home-manager.url = "github:nix-community/home-manager/release-26.11";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";

    # Hardware
    nixos-hardware.url = "github:NixOS/nixos-hardware/master";

    # Browser
    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Fish
    kubectx = {
      # For completions
      url = "github:ahmetb/kubectx";
      flake = false;
    };

    # Git worktrees: a single bash script, packaged in modules/home/dev/git.nix
    wt = {
      url = "github:alexandre-dos-reis/wt";
      flake = false;
    };

    # Local webmail over notmuch: package + Home Manager module (modules/home/shells/vimail.nix).
    # Private repo, hence ssh.
    vimail = {
      url = "git+ssh://git@github.com/alexandre-dos-reis/vimail?ref=feat/nix-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    # Ponytail: agent skills (against over-engineering), wired up in
    # modules/home/dev/agents.nix
    ponytail = {
      url = "git+https://github.com/DietrichGebert/ponytail";
      flake = false;
    };

    # Product Engineer Kit: agent skills (pek-auto-improve), wired up in
    # modules/home/dev/agents.nix
    product-engineer-kit = {
      url = "git+https://github.com/codeursenior/product-engineer-kit";
      flake = false;
    };

    # Matt Pocock's agent skills (pr, grill-me, grill-with-docs, grilling, domain-modeling), wired up in modules/home/dev/agents.nix
    mattpocock-skills = {
      url = "github:mattpocock/skills";
      flake = false;
    };

    # Uncloud CLI (uc): release binary, packaged in modules/home/dev/containers.nix;
    # `nix flake update uncloud` picks up the latest release
    uncloud = {
      url = "https://github.com/psviderski/uncloud/releases/latest/download/uc_linux_amd64.tar.gz";
      flake = false;
    };

    # Rex
    # The nixpkgs follows keeps renux off its own pinned unstable, but unstable's
    # GTK 4.24 still breaks it under Hyprland 0.57 (Wayland error 71) — see the
    # overrideAttrs in modules/nixos/rex.nix, which rebuilds it
    # against stable's GTK. This follows cannot point at "nixpkgs": stable has no
    # zig_0_17. (Its third_party/ghostty submodule is only needed for a plain zig
    # build; the nix package takes ghostty from its own flake input.)
    rex.url = "https://pkgs.superlogical.com/rex/nix/snapshot.tar.gz";
    renux = {
      # Fork's `nix` branch: upstream plus personal additions (floating panes in the
      # sidebar, their chips, recent folders in $XDG_STATE_HOME…), rebased by
      # `mise run renux-sync`. The fork's fix/recent-paths-in-state-dir is the head of
      # zenodea/renux#37: keep it until upstream merges or closes that PR.
      url = "github:alexandre-dos-reis/renux/nix";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
    };

    # Auto-import every module of a directory (modules/home/<host>.nix)
    import-tree.url = "github:vic/import-tree";

    # Editors
    vscode-extensions.url = "github:nix-community/nix-vscode-extensions";

    # Langs
    zig.url = "github:mitchellh/zig-overlay";

    # Hyprland
    hyprland.url = "github:hyprwm/Hyprland";
  };

  outputs = inputs: let
    inherit (import ./helpers/mkSystems.nix inputs) mkSystems;
  in {
    nixosConfigurations = mkSystems [
      {
        hostname = "pangolin";
        system = "x86_64-linux";
        # Names in ./modules/nixos (file without .nix, or folder), on top of
        # ./hosts/<hostname> and ./modules/nixos/base.nix, which are always imported.
        nixosModules = [
          "gnome"
          "caddy"
          "brave"
          "chrome"
          "docker"
          "fish"
          "hyprland"
          "keyboard-layout"
          "keyd"
          "printers"
          "rex"
        ];
        # Paths under ./home, imported with import-tree: every *.nix inside, except paths containing /_.
        homeModules = [
          "shells"
          "terminals"
          "editors"
          "dev"
          "hyprland"
        ];
      }
      {
        hostname = "phoenix";
        system = "x86_64-linux";
        nixosModules = [
          "gnome"
          "caddy"
          "brave"
          "chrome"
          "rex"
          "fish"
          "keyd"
        ];
        # Runs GNOME, not hyprland: no "hyprland" (rofi, wayle...).
        homeModules = [
          "shells"
          "terminals"
          "editors"
          "dev"
        ];
      }
    ];
  };
}
