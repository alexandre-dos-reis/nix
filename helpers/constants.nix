{
  # Where this repo is checked out on disk, relative to $HOME. Nix only sees the
  # flake's store copy, not the working tree, so out-of-store symlinks and nh must
  # be told the live location explicitly.
  # This has to match the path of this repo relative to the current user home
  flakeDir = "dev/nix-config";
}
