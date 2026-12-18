{ inputs, ... }:
let
  inherit (inputs) nixos-raspberrypi;
in
{
  imports = [
    nixos-raspberrypi.nixosModules.nixpkgs-rpi
    nixos-raspberrypi.lib.inject-overlays
    nixos-raspberrypi.nixosModules.sd-image
    inputs.kvmd.nixosModules.v2-hdmi-rpi4
  ];

  _module.args = { inherit nixos-raspberrypi; };
  nixpkgs.hostPlatform = "aarch64-linux";
  boot.supportedFilesystems.zfs = false;

  hardware.raspberry-pi.config.all.dt-overlays.spi0-1cs.enable = true;
  services.udev.extraRules = ''
    KERNEL=="spidev0.0", GROUP="kvmd", MODE="0660"
    SUBSYSTEM=="video4linux", KERNEL=="video*", SUBSYSTEMS=="usb", ATTR{index}=="0", SYMLINK+="kvmd-usb-video"
  '';
}
