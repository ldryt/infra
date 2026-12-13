{ config, ... }:
{
  ldryt-infra.monitoring.blackbox.targets = {
    http_ok = [
      "https://${config.ldryt-infra.dns.records.authelia}/api/health"
    ];
    http_protected = [
      "https://${config.ldryt-infra.dns.records.authelia}/api/oidc/userinfo"
    ];
  };
}
