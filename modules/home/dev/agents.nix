# Coding agents (Claude Code, pi): skills declared once, linked for each agent.
{
  config,
  pkgs,
  inputs,
  ...
}: let
  # Ponytail: "lazy senior dev" skills that keep coding agents from
  # over-engineering. Pinned by the `ponytail` flake input
  # (update with: nix flake update ponytail).
  ponytailSkills = {
    ponytail = "${inputs.ponytail}/skills/ponytail";
    ponytail-audit = "${inputs.ponytail}/skills/ponytail-audit";
    ponytail-debt = "${inputs.ponytail}/skills/ponytail-debt";
    ponytail-gain = "${inputs.ponytail}/skills/ponytail-gain";
    ponytail-help = "${inputs.ponytail}/skills/ponytail-help";
    ponytail-review = "${inputs.ponytail}/skills/ponytail-review";
  };

  # Product Engineer Kit: turns a session's corrections into lasting
  # improvements (asks before editing anything).
  skills =
    ponytailSkills
    // {
      pek-auto-improve = "${inputs.product-engineer-kit}/skills/pek-auto-improve";
      # Matt Pocock: PR body template (summary diagram, evidence, merge danger).
      pr = "${inputs.mattpocock-skills}/skills/engineering/pr";
    };
in {
  programs.claude-code = {
    enable = true;
    # preferXdgDirectories only moves it from stateVersion 26.11 on (we're on 23.11).
    # Exports CLAUDE_CONFIG_DIR, which Claude Code reads.
    configDir = "${config.xdg.configHome}/claude";
    inherit skills;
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
