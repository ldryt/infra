{ config, ... }:
{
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

  virtualisation.oci-containers.containers.archiveteam-warrior.environment = {
    CONCURRENT_ITEMS = "6";
    DOWNLOADER = "ldryt";
  };

  services.nginx.virtualHosts.${config.ldryt-infra.dns.records.archiveteam} = {
    enableACME = true;
    forceSSL = true;
    extraConfig = "include ${./authelia/nginx-location.conf};";
    locations."/" = {
      proxyPass = "http://127.0.0.1:8001";
      proxyWebsockets = true;
      extraConfig = "include ${./authelia/nginx-authrequest.conf};";
    };
  };
}
