# vimail (~/dev/vimail): local webmail over the notmuch index from email.nix,
# opened as a desktop app in its own Chrome window.
{
  config,
  lib,
  pkgs,
  ...
}: let
  port = "8025";
  # Not packaged yet: `mise run release` in ~/dev/vimail builds it with its assets.
  bin = "${config.home.homeDirectory}/dev/vimail/target/release/vimail";
in {
  systemd.user.services.vimail = {
    Unit = {
      Description = "vimail local webmail";
      # Stays inactive until the release build exists.
      ConditionFileIsExecutable = bin;
    };
    Install.WantedBy = ["default.target"];
    Service = {
      ExecStart = bin;
      Environment = [
        "PORT=${port}"
        "PATH=${lib.makeBinPath [config.programs.notmuch.package]}"
      ];
      Restart = "on-failure";
    };
  };

  # Chrome's app mode: no tabs or address bar. Its own profile keeps extensions
  # out, so Vimium no longer takes vimail's keys.
  xdg.desktopEntries.vimail = {
    name = "vimail";
    genericName = "Webmail";
    exec = "${pkgs.google-chrome}/bin/google-chrome-stable --app=http://127.0.0.1:${port} --user-data-dir=${config.xdg.dataHome}/vimail/chrome --class=vimail";
    icon = "internet-mail";
    categories = ["Network" "Email"];
    terminal = false;
  };
}
