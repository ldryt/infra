import ../../../modules/disko.nix {
  device = "/dev/disk/by-id/nvme-eui.0026b7682f3949b5";
  swapSize = "16G";
  rootSize = "512M";
  luks.passwordFile = "/tmp/disk.key";
}
