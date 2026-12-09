# vimail: local webmail over the gmail account from email.nix. Its module adds
# the notmuch index, the server on 127.0.0.1:8025 and the "vimail" desktop entry.
{
  inputs,
  pkgs,
  ...
}: {
  imports = [inputs.vimail.homeManagerModules.default];

  programs.vimail = {
    enable = true;
    account = "gmail";
    browser = pkgs.google-chrome; # already installed (apps.nix)
  };
}
