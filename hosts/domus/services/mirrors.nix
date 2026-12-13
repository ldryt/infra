{
  imports = [ ../../../modules/mirrors ];

  fileSystems."/srv/mirrors" = {
    device = "/dev/disk/by-label/mirrors";
    fsType = "ext4";
    options = [
      "nofail"
      "nodev"
      "nosuid"
      "noexec"
      "x-systemd.device-timeout=5s"
    ];
  };
}
