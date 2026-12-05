{
  pkgs,
  inputs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    slack
    dig
    usbutils
    pciutils
    pavucontrol
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    kooha
  ];
}
