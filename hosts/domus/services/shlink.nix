{ config, pkgs, ... }:
let
  dataDir = "/var/lib/shlink";
  bind = "127.0.0.1:44086";
in
{
  ldryt-infra.persist.directories = [
    {
      directory = dataDir;
      mode = "0700";
    }
  ];
  systemd.tmpfiles.rules = [ "d ${dataDir}/data 0700 1001 1001 -" ];

  sops.secrets."services/shlink/server/env" = { };
  virtualisation.oci-containers.containers.shlink = {
    # renovate: datasource=docker depName=ghcr.io/getshlink/shlink
    image = "ghcr.io/getshlink/shlink:5.1.9@sha256:248d38c8d7fdba90d9e0c3c7ea9e73ef73ec9f54f7f46faf8f369153cc889aab";
    environment = {
      DEFAULT_DOMAIN = config.ldryt-infra.dns.zone;
      IS_HTTPS_ENABLED = "true";
      BASE_PATH = "/link";
    };
    environmentFiles = [ config.sops.secrets."services/shlink/server/env".path ];
    ports = [ "${bind}:8080" ];
    volumes = [ "${dataDir}/data:/etc/shlink/data" ];
  };

  services.nginx.virtualHosts."${config.ldryt-infra.dns.zone}".locations."/link/".proxyPass = "http://${bind}";

  sops.secrets."backups/restic/repos/shlink/password" = { };
  ldryt-infra.backups.repos.shlink = {
    passwordFile = config.sops.secrets."backups/restic/repos/shlink/password".path;
    paths = [ "/tmp/shlink.sqlite" ];
    backupPrepareCommand = "${pkgs.sqlite}/bin/sqlite3 -readonly ${dataDir}/data/database.sqlite '.backup /tmp/shlink.sqlite'";
  };
}
