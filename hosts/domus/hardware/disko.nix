import ../../../modules/disko.nix {
  device = "/dev/nvme0n1";
  swapSize = "16G";
  rootSize = "512M";
  luks.passwordFile = "/tmp/disk.key";
}
