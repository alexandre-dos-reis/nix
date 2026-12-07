{
  pkgs,
  inputs,
  ...
}: {
  home.packages = with pkgs; [
    k9s
    lazydocker
    # Uncloud CLI: not in nixpkgs, the release binary (static Go) comes from the flake input
    (runCommand "uncloud" {} "install -Dm755 ${inputs.uncloud}/uc $out/bin/uc")
    # kubectl
  ];
}
