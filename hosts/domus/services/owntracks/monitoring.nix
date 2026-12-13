{ config, ... }:
{
  ldryt-infra.monitoring.blackbox.targets.http_ok = [
    "https://${config.ldryt-infra.dns.records.owntracks}/"
  ];
}
