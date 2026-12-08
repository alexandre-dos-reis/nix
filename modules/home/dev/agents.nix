# Coding agents (Claude Code, pi): skills declared once, linked for each agent.
{
  config,
  pkgs,
  inputs,
  lib,
  ...
}: let
  # { name = "<dir>/name"; } for each listed skill folder of a repo.
  from = dir: names: lib.genAttrs names (name: "${dir}/${name}");

  skills =
    # Ponytail: "lazy senior dev" skills that keep coding agents from
    # over-engineering (update with: nix flake update ponytail).
    from "${inputs.ponytail}/skills" [
      "ponytail"
      "ponytail-audit"
      "ponytail-debt"
      "ponytail-gain"
      "ponytail-help"
      "ponytail-review"
    ]
    # Product Engineer Kit: turns a session's corrections into lasting
    # improvements (asks before editing anything).
    // from "${inputs.product-engineer-kit}/skills" ["pek-auto-improve"]
    # Matt Pocock: PR body template; relentless interviewing to sharpen a plan
    # (grill-with-docs also checks the docs); domain glossary and ADRs.
    // from "${inputs.mattpocock-skills}/skills/engineering" [
      "pr"
      "grill-with-docs"
      "domain-modeling"
    ]
    // from "${inputs.mattpocock-skills}/skills/productivity" [
      "grill-me"
      "grilling"
    ];
in {
  programs.claude-code = {
    enable = true;
    # preferXdgDirectories only moves it from stateVersion 26.11 on (we're on 23.11).
    # Exports CLAUDE_CONFIG_DIR, which Claude Code reads.
    configDir = "${config.xdg.configHome}/claude";
    inherit skills;
    # Global CLAUDE.md, read by every session.
    context = ''
      - Commandes longues : faire apparaître la sortie au fur et à mesure. Pas de `| tail` ni de capture `$(…)` sur la commande principale, forcer l'affichage ligne par ligne (`stdbuf -oL`, `python3 -u`) et afficher dès le démarrage une ligne horodatée `0/<total>`, puis une ligne de progression horodatée `n/<total>` environ toutes les 30 s.
    '';
  };

  home.packages = [pkgs.pi-coding-agent];

  # Keep the Nix claude (it ships alsa-lib, so /voice records through ALSA): stop
  # Claude Code's native self-updater from reinstalling ~/.local/bin/claude.
  home.sessionVariables.DISABLE_AUTOUPDATER = "1";

  # pi-coding-agent reads the same SKILL.md format from ~/.pi/agent/skills.
  home.file = builtins.listToAttrs (map (name: {
    name = ".pi/agent/skills/${name}";
    value.source = skills.${name};
  }) (builtins.attrNames skills));
}
