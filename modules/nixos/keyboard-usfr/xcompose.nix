{
  config,
  lib,
  pkgs,
  ...
}: let
  layers = config.services.keyd.keyboards.default.settings;
  # every character typed by ./keyd-french.nix
  chars = lib.unique (lib.attrValues layers.french ++ lib.attrValues layers."french+shift");
in {
  environment.sessionVariables.XCOMPOSEFILE = "/etc/X11/XCompose";

  system.userActivationScripts.linkXCompose = {
    text = ''
      ln -sfn /etc/X11/XCompose $HOME/.XCompose
    '';
  };

  # keyd ships the sequence of every character in keyd.compose (see `man keyd`), but it is ~34k
  # lines, too big for some apps: keep only the lines of our characters, e.g. `<Cancel> <0> <2> <x> : "é"`.
  environment.etc."X11/XCompose".source = pkgs.runCommand "keyd-xcompose" {} ''
    grep --fixed-strings \
      ${lib.concatMapStringsSep " " (c: "-e ${lib.escapeShellArg '': "${c}"''}") chars} \
      ${config.services.keyd.package}/share/keyd/keyd.compose > $out

    # fail the build if a character has no sequence in keyd.compose
    test "$(wc -l < $out)" -eq ${toString (lib.length chars)}
  '';
}
