# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Applying changes

**NixOS hosts** (pangolin):
```bash
sudo nixos-rebuild switch --flake ".#<hostname>"
# or with nh (preferred, configured in modules/home/dev/nh.nix):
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
mise run clean    # deletes generations older than 7 days
# nh auto-cleans, keeping last 10 generations (see nh.nix)
```

**Prefetch a GitHub input:**
```bash
mise run nix-prefetch-github <user> <repo>
```

**Sync the Renux fork with upstream** (rebases its branches, rebuilds `nix`, bumps the input):
```bash
mise run renux-sync
```

Tasks live in `mise.toml`; `mise tasks` lists them.

## Architecture

### Entry point: `flake.nix`

Defines two output types built via helpers in `helpers.nix`:

- `nixosConfigurations` — full NixOS systems, built with `mkSystems`
- `homeConfigurations` — home-manager standalone for non-NixOS hosts, built with `mkHomes`

Both helpers wire up the flake inputs, inject `pkgs-unstable`, and resolve the correct module path based on hostname. Linux only — macOS/nix-darwin is not supported.

### Host configs: `hosts/<hostname>/`

`hosts/<hostname>/` is imported whole with `inputs.import-tree` (`configuration.nix`, `hardware-configuration.nix`, and any other `*.nix` there). Shared NixOS modules live in `modules/nixos/` (`base` — nix, nh, boot, network, locale, audio, user — always imported by `mkSystems`; then `gnome`, keyboard, docker, hyprland, printers, rex…); each host picks them in `flake.nix` with `nixosModules = ["caddy" "rex"];` (file name without `.nix`, or folder name, in `modules/nixos/`).

### Home config: `modules/home/`

No per-host home file: each host in `flake.nix` lists its `homeModules` (category folders under `modules/home/`); `modules/home/home.nix` is always imported, passed to `inputs.import-tree` by `helpers/mkSystems.nix`.

- `home.nix` — common base (imports `apps.nix`)
- category folders (`shells/`, `terminals/`, `editors/`, `hyprland/`, `dev/`) — per-program home-manager configs grouped by theme; no `default.nix`: the whole folder is imported with `inputs.import-tree`, which picks every `*.nix` except paths containing `/_` (use that prefix for data files like `shells/_aliases.nix`)
- `apps.nix` — GUI applications shared by every host
- `user.nix` (data, `import`ed by modules), `colors/`

### Helpers: `modules/home/helpers/`

`links.nix` defines two options, available in every home-manager module. Each maps a destination to a path literal, and the directory is linked there as an editable out-of-store symlink pointing at the live checkout (`flakeDir` in `constants.nix`):

```nix
{
  linkInDotConfig.nvim = ./nvim; # ~/.config/nvim
  linkInHome.".claude/hooks" = ./hooks; # ~/.claude/hooks
}
```

The destination is relative to `xdg.configHome` (`~/.config` by default) for `linkInDotConfig`, which feeds `xdg.configFile`, and to `~` for `linkInHome`, which feeds `home.file`. Several modules can each add their own entries; the same destination set twice with different sources is an error.

### Two nixpkgs channels

- `pkgs` → `nixpkgs` (stable, currently `nixos-26.11`; `home-manager` tracks the matching `release-26.11`) — used for most packages
- `pkgs-unstable` → `nixpkgs-unstable` — injected as `extraSpecialArgs`; use it for packages that need a newer version than stable provides

### Colors / theming

`modules/home/colors/` — palette defined in `base.json`/`palette.json`, with a `script.js` to regenerate derived values. Referenced in Hyprland and waybar configs.

## Conventions

- **Official module options first.** Always go through NixOS's or Home Manager's own options (`services.*`, `programs.*`, their `settings`) rather than hand-written systemd units, `writeText`/`writeShellScript` or `preStart` scripts: that is what stays compatible across releases, follows nixpkgs updates, is documented, and accumulates no technical debt. When a module's default gets in the way, override that one option (`lib.mkForce`) rather than replacing the module. Go lower only when no module fits, and say why before doing it.

## Key files

| File | Purpose |
|---|---|
| `flake.nix` | All inputs and output declarations |
| `helpers.nix` | `mkSystems` builder |
| `modules/home/constants.nix` | Shared constants (editor, colors, fonts) |
| `modules/home/dev/nh.nix` | `nh` configured with flake path `~/dev/nix-config` |
| `modules/nixos/` | Shared NixOS modules across hosts |

## Package search resources

- https://mynixos.com/ — packages + home-manager options
- https://search.nixos.org/packages — NixOS packages
- https://mipmip.github.io/home-manager-option-search/ — home-manager options
- https://lazamar.co.uk/nix-versions — find which nixpkgs revision has a specific package version
