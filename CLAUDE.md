# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Applying changes

**NixOS hosts** (pangolin):
```bash
sudo nixos-rebuild switch --flake ".#<hostname>"
# or with nh (preferred, configured in home/alex/dev/nh.nix):
nh os switch
```

**Home-manager standalone** (pop-os, kavval — non-NixOS Linux):
```bash
home-manager switch --flake ".#alex@<hostname>"
# or:
nh home switch
```

**Flake update:**
```bash
nix flake update
```

**Garbage collection:**
```bash
just clean        # deletes generations older than 7 days
# nh auto-cleans, keeping last 10 generations (see nh.nix)
```

**Prefetch a GitHub input:**
```bash
just nix-prefetech-github <user> <repo>
```

## Architecture

### Entry point: `flake.nix`

Defines two output types built via helpers in `helpers.nix`:

- `nixosConfigurations` — full NixOS systems, built with `mkSystems`
- `homeConfigurations` — home-manager standalone for non-NixOS hosts, built with `mkHomes`

Both helpers wire up the flake inputs, inject `pkgs-unstable`, and resolve the correct module path based on hostname. Linux only — macOS/nix-darwin is not supported.

### Host configs: `hosts/nixos/<hostname>/`

Each host has a `default.nix` (entry, just imports `configuration.nix`) and a `configuration.nix` that sets NixOS options (bootloader, networking, display manager, system packages, users). Shared NixOS modules live in `hosts/nixos/common/` (keyboard, docker, hyprland, printers).

### Home config: `home/alex/`

`home.nix` — entry point, imported by both NixOS and standalone home-manager. Imports:
- Category folders (`shells/`, `terminals/`, `editors/`, `hyprland/`, `dev/`) — per-program home-manager configs grouped by theme; each has a `default.nix` importing its programs.
- `hosts/<hostname>/` — per-host home entry (imported next to `home.nix` by `helpers.nix`); it imports the categories and modules that host needs.
- `packages.nix` — `home.packages` list
- `files/` — raw file/script installations
- `scripts/` — custom nix-built scripts

### Helpers: `home/alex/helpers/`

`links.nix` defines two options, available in every home-manager module. Each maps a destination to a path literal, and the directory is linked there as an editable out-of-store symlink pointing at the live checkout (`flakeDir` in `constants.nix`):

```nix
{
  linkInDotConfig.nvim = ./nvim; # ~/.config/nvim
  linkInHome.".claude/hooks" = ./hooks; # ~/.claude/hooks
}
```

The destination is relative to `~/.config` for `linkInDotConfig` and to `~` for `linkInHome`. Several modules can each add their own entries; the same destination set twice with different sources is an error.

### Two nixpkgs channels

- `pkgs` → `nixpkgs` (stable, currently `nixos-26.05`; `home-manager` tracks the matching `release-26.05`) — used for most packages
- `pkgs-unstable` → `nixpkgs-unstable` — injected as `extraSpecialArgs`; use it for packages that need a newer version than stable provides

### Colors / theming

`home/alex/colors/` — palette defined in `base.json`/`palette.json`, with a `script.js` to regenerate derived values. Referenced in Hyprland and waybar configs.

## Key files

| File | Purpose |
|---|---|
| `flake.nix` | All inputs and output declarations |
| `helpers.nix` | `mkSystems` builder |
| `home/alex/constants.nix` | Shared constants (editor, colors, fonts) |
| `home/alex/dev/nh.nix` | `nh` configured with flake path `~/dev/nix-config` |
| `hosts/nixos/common/` | Shared NixOS modules across hosts |

## Package search resources

- https://mynixos.com/ — packages + home-manager options
- https://search.nixos.org/packages — NixOS packages
- https://mipmip.github.io/home-manager-option-search/ — home-manager options
- https://lazamar.co.uk/nix-versions — find which nixpkgs revision has a specific package version
