{ config, ... }:
let
  host = config.ldryt-infra.dns.records.archiveteam;
  warrior = "http://127.0.0.1:8001";
in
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

  ldryt-infra.monitoring.blackbox.targets.http_ok = [ "https://${host}/health" ];

  services.nginx.virtualHosts.${host} = {
    enableACME = true;
    forceSSL = true;
    extraConfig = "include ${./authelia/nginx-location.conf};";
    locations."/" = {
      proxyPass = warrior;
      proxyWebsockets = true;
      extraConfig = "include ${./authelia/nginx-authrequest.conf};";
    };

    locations."= /health".extraConfig = ''
      auth_request /internal/warrior-health;
      empty_gif;
    '';
    locations."= /internal/warrior-health" = {
      proxyPass = "${warrior}/index.html";
      extraConfig = ''
        internal;
        proxy_method GET;
        proxy_pass_request_headers off;
        proxy_pass_request_body off;
        proxy_set_header Content-Length "";
      '';
    };
  };
}
