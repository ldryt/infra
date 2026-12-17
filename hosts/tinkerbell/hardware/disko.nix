import ../../../modules/disko.nix {
  device = "/dev/nvme0n1";
  swapSize = "32G";
  rootSize = "2G";
  luks.askPassword = true;
}
