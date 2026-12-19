# GUI applications, shared by every host (GNOME and hyprland alike).
{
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
    };
in {
  home.packages = with pkgs; [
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
