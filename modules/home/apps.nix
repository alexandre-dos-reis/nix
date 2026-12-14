# GUI applications, shared by every host (GNOME and hyprland alike).
{
  config,
  pkgs,
  pkgs-unstable,
  ...
}: let
  # Not in nixpkgs: the upstream AppImage, wrapped in an FHS env.
  weftcut = let
    pname = "weftcut";
    version = "0.9.1";
    src = pkgs.fetchurl {
      url = "https://github.com/WeftCut/WeftCut/releases/download/v${version}/WeftCut-linux-x86_64.AppImage";
      hash = "sha256-mUI+s8vHXccgdZK/CLV3md8KitN64UGWDHncCKHhExE=";
    };
    contents = pkgs.appimageTools.extract {inherit pname version src;};
  in
    pkgs.appimageTools.wrapType2 {
      inherit pname version src;
      # Its export goes through a native ffmpeg, looked up in PATH.
      extraPkgs = pkgs: [pkgs.ffmpeg];
      extraInstallCommands = ''
        install -Dm444 ${contents}/WeftCut.desktop -t $out/share/applications
        substituteInPlace $out/share/applications/WeftCut.desktop --replace-fail 'Exec=AppRun' 'Exec=weftcut'
        install -Dm444 ${contents}/WeftCut.png -t $out/share/icons/hicolor/1024x1024/apps
      '';
      passthru = {inherit contents;};
    };
in {
  # Claude Code drives WeftCut over MCP. The CLI (a static binary) and the skill
  # come from the package itself rather than the copies the app drops in
  # ~/.config/WeftCut, so they follow each version bump.
  programs.claude-code = {
    mcpServers.weftcut = {
      type = "stdio";
      command = "${weftcut.contents}/resources/cli/weftcut";
      args = ["mcp"];
    };
    skills.weftcut = "${weftcut.contents}/resources/skills/weftcut";
  };

  # Ardour looks for LV2 plugins in ~/.lv2 but not in the Nix profile, and
  # LV2_PATH from home.sessionVariables does not reach apps started by Hyprland.
  home.file.".lv2".source = config.lib.file.mkOutOfStoreSymlink "${config.home.profileDirectory}/lib/lv2";

  home.packages = with pkgs; [
    ardour
    # LV2 plugins for Ardour: x42-dpl (limiter), loudness meters...
    x42-plugins
    blender
    deluge
    brave
    google-chrome
    libreoffice
    vlc
    weftcut
    # Parametric 3D CAD, only in unstable for now.
    pkgs-unstable.solidcraft
  ];
}
