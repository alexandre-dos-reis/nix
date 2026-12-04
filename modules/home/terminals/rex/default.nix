# rex-window-titles (~/bin, installed below) mirrors each Rex
# window's focused pane title into the window's label, which is the only thing
# Renux shows on a tab you are not looking at. See the script's own header.
#
# The service hangs off graphical-session.target, not default.target: its
# `rex events` spawns the user Rex server when none runs, and every pane inherits
# that server's environment, so it must start after Hyprland has imported
# WAYLAND_DISPLAY (else Neovim finds no wl-copy and yanks stay inside it). The
# script exits when the server goes away, which systemd turns into a reconnect.
{
  lib,
  pkgs,
  ...
}: {
  # Rex and Renux configs, linked whole out of the repo.
  linkInDotConfig.rex = ./rex;
  linkInDotConfig.renux = ./renux;
  # Claude Code hook, wired up in ~/.claude/settings.json.
  linkInHome.".claude/hooks" = ./claude-hooks;
  # Teaches Claude rex-helper: helpers and long commands as floating panes.
  programs.claude-code.skills.rex-helpers = ./skill;

  # Scripts on PATH via ~/bin.
  home.file."bin/rex-helper".source = ./bin/rex-helper;
  home.file."bin/rex-sessionizer".source = ./bin/rex-sessionizer;
  home.file."bin/rex-window-titles".source = ./bin/rex-window-titles;

  systemd.user.services.rex-window-titles = {
    Unit = {
      Description = "Keep Rex window labels on their pane's title";
      PartOf = ["graphical-session.target"];
      After = ["graphical-session.target"];
      # rex comes from the NixOS module (services.rex.enable), so the unit
      # simply stays inactive on hosts that don't have it.
      ConditionFileIsExecutable = "/run/current-system/sw/bin/rex";
    };
    Install.WantedBy = ["graphical-session.target"];
    Service = {
      Type = "simple";
      ExecStart = "%h/bin/rex-window-titles";
      Environment = ["PATH=${lib.makeBinPath (with pkgs; [bash coreutils jq])}:/run/current-system/sw/bin"];
      Restart = "always";
      # The server may not be up yet, and every exit here is a reconnect.
      RestartSec = 5;
    };
  };
}
