# rex-window-titles (~/bin, installed below) mirrors each Rex
# window's focused pane title into the window's label, which is the only thing
# Renux shows on a tab you are not looking at. See the script's own header.
#
# The service hangs off graphical-session.target, not default.target: its
# `rex events` spawns the user Rex server when none runs, and every pane inherits
# that server's environment, so it must start after Hyprland has imported
# WAYLAND_DISPLAY (else Neovim finds no wl-copy and yanks stay inside it). The
# script exits when the server goes away, which systemd turns into a reconnect.
# A server spawned that way keeps only a fixed set of variables, without
# HYPRLAND_INSTANCE_SIGNATURE (hyprctl then fails in every pane): ExecStartPre
# starts it first with that variable passed through.
{
  lib,
  pkgs,
  ...
}: {
  # Rex and Renux configs: ./.config.rex and ./.config.renux, linked by convention.
  # Claude Code hook, wired up in ~/.config/claude/settings.json
  # (programs.claude-code.configDir, see dev/agents.nix).
  linkInDotConfig."claude/hooks" = ./claude-hooks;
  # Claude Code mod: in every session started inside Rex, each background Bash
  # command (rex-task-view) and each subagent (rex-agent-view) gets a minimized
  # floating pane following its output, through rex-helper. Calls are never
  # rewritten and nothing is added to the prompt; a band shows it, /rex-helpers
  # toggles it.
  # Linked from the checkout rather than through programs.claude-code.plugins,
  # whose wrapper links each child into the store: Claude Code then refuses the
  # hooks module as resolving outside the plugin's directory.
  linkInDotConfig."claude/skills/rex-helpers-band" = ./claude-mod;

  # Scripts on PATH via ~/bin.
  home.file."bin/rex-helper".source = ./bin/rex-helper;
  home.file."bin/rex-agent-view".source = ./bin/rex-agent-view;
  home.file."bin/rex-task-view".source = ./bin/rex-task-view;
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
      # `-`: on GNOME the variable is unset, and a running server only warns.
      ExecStartPre = "-/run/current-system/sw/bin/rex server start --env HYPRLAND_INSTANCE_SIGNATURE";
      ExecStart = "%h/bin/rex-window-titles";
      Environment = ["PATH=${lib.makeBinPath (with pkgs; [bash coreutils jq])}:/run/current-system/sw/bin"];
      Restart = "always";
      # The server may not be up yet, and every exit here is a reconnect.
      RestartSec = 5;
    };
  };
}
