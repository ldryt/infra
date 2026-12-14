{ config, ... }:
let
  host = config.ldryt-infra.dns.records.archiveteam;
  warrior = "http://127.0.0.1:8001";
in
{
  imports = [ (import ./monitoring.nix { inherit warrior; }) ];

  fileSystems."/mnt/archiveteam" = {
    device = "/dev/mapper/archiveteam";
    fsType = "ext4";
    options = [
      "noatime"
      "nodev"
      "nosuid"
      "nofail"
      "x-systemd.device-timeout=30s"
    ];
  };

  systemd.services.podman-archiveteam-warrior = {
    wantedBy = [ "mnt-archiveteam.mount" ];
    bindsTo = [ "mnt-archiveteam.mount" ];
  };

  virtualisation.oci-containers.containers.archiveteam-warrior.environment = {
    CONCURRENT_ITEMS = "6";
    DOWNLOADER = "ldryt";
  };

  services.nginx.virtualHosts.${host} = {
    enableACME = true;
    forceSSL = true;
    extraConfig = "include ${../authelia/nginx-location.conf};";
    locations."/" = {
      proxyPass = warrior;
      proxyWebsockets = true;
      extraConfig = "include ${../authelia/nginx-authrequest.conf};";
    };
  };
}
