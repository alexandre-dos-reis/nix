# pli: local mail client (a Tauri app) over the gmail account from email.nix.
# Its module adds the notmuch index, the `pli` command and desktop entry; pli
# runs mbsync itself while its window is open.
{inputs, ...}: {
  imports = [inputs.pli.homeManagerModules.default];

  programs.pli = {
    enable = true;
    account = "gmail";
  };
}
