{
  lib,
  host,
  ...
}: {
  imports =
    [
      ./git.nix
      ./ssh.nix
      ./direnv.nix
      ./npm.nix
      ./nh.nix
    ]
    ++ lib.optional (host.hostname == "phoenix") ./mise.nix;
}
