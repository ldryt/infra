{ config, ... }:
{
  ldryt-infra.monitoring.blackbox.targets = {
    http_ok = [ "https://${config.ldryt-infra.dns.records.immich}/api/server/ping" ];
    http_protected = [ "https://${config.ldryt-infra.dns.records.immich}/api/auth/status" ];
  };
}
