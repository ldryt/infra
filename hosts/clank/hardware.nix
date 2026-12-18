{ inputs, ... }:
let
  inherit (inputs) nixos-raspberrypi;
in
{
  imports = [
    nixos-raspberrypi.nixosModules.nixpkgs-rpi
    nixos-raspberrypi.lib.inject-overlays
    nixos-raspberrypi.nixosModules.sd-image
    nixos-raspberrypi.nixosModules.raspberry-pi-4.base
  ];

  _module.args = { inherit nixos-raspberrypi; };
  nixpkgs.hostPlatform = "aarch64-linux";
  boot.supportedFilesystems.zfs = false;
}
