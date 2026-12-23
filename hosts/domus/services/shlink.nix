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

  systemd.services.podman-shlink = {
    unitConfig.RequiresMountsFor = [ dataDir ];
    preStart = "mkdir -p -m 0700 ${dataDir}/data";
  };

  sops.secrets."services/shlink/server/env" = { };
  virtualisation.oci-containers.containers.shlink = {
    # renovate: datasource=docker depName=ghcr.io/getshlink/shlink
    image = "ghcr.io/getshlink/shlink:5.2.1@sha256:541d6ac3d3465e82588b716a48b3aa0d43ae5fec7c8b01ec78e8b185bef651f1";
    environment = {
      DEFAULT_DOMAIN = config.ldryt-infra.dns.zone;
      IS_HTTPS_ENABLED = "true";
      BASE_PATH = "/link";
    };
    environmentFiles = [ config.sops.secrets."services/shlink/server/env".path ];
    ports = [ "${bind}:8080" ];
    volumes = [ "${dataDir}/data:/etc/shlink/data:U" ];
  };

  services.nginx.virtualHosts."${config.ldryt-infra.dns.zone}".locations."/link/".proxyPass = "http://${bind}";

  services.nginx.virtualHosts."${config.ldryt-infra.dns.records.shlink}" = {
    enableACME = true;
    forceSSL = true;
    root = pkgs.fetchzip rec {
      # renovate: datasource=github-releases depName=getshlink/shlink-web-client extractVersion=^v(?<version>[0-9.]+)$
      version = "4.9.1";
      pname = "shlink-web-client";
      url = "https://github.com/getshlink/shlink-web-client/releases/download/v${version}/shlink-web-client_${version}_dist.zip";
      hash = "sha256-UhkMIZYDebfySs/X7y04Gq3a+YiyLD9Oouo7k/mxPGc=";
    };
    locations."/".tryFiles = "$uri $uri/ /index.html";
  };

  sops.secrets."backups/restic/repos/shlink/password" = { };
  ldryt-infra.backups.repos.shlink = {
    passwordFile = config.sops.secrets."backups/restic/repos/shlink/password".path;
    paths = [ "/tmp/shlink.sqlite" ];
    backupPrepareCommand = "${pkgs.sqlite}/bin/sqlite3 -readonly ${dataDir}/data/database.sqlite '.backup /tmp/shlink.sqlite'";
  };
}
