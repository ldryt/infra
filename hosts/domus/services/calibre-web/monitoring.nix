{ config, ... }:
{
  ldryt-infra.monitoring.blackbox.targets.http_ok = [
    "http://${config.ldryt-infra.dns.records.calibre-web}/"
  ];
}
