# vimail: local mail client (a Tauri app) over the gmail account from email.nix.
# Its module adds the notmuch index, the `vimail` command and desktop entry; vimail
# runs mbsync itself while its window is open.
{inputs, ...}: {
  imports = [inputs.vimail.homeManagerModules.default];

  programs.vimail = {
    enable = true;
    account = "gmail";
  };
}
