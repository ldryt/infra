{ config, lib, ... }:
{
  services.prometheus.exporters.postfix = lib.mkIf config.ldryt-infra.monitoring.enable {
    enable = true;
    listenAddress = config.ldryt-infra.monitoring.listenAddress;
  };
  ldryt-infra.monitoring.endpoints.postfix.port = config.services.prometheus.exporters.postfix.port;

  ldryt-infra.monitoring.blackbox.targets = {
    http_ok = [
      "https://${config.ldryt-infra.dns.records.mailserver-autoconfig}/mail/config-v1.1.xml"
    ];
    tcp_connect = [
      "${config.ldryt-infra.dns.records.mailserver}:25"
      "${config.ldryt-infra.dns.records.mailserver}:993"
      "${config.ldryt-infra.dns.records.mailserver}:465"
    ];
    tcp_fail = [
      "${config.ldryt-infra.dns.records.mailserver}:587"
      "${config.ldryt-infra.dns.records.mailserver}:4190"
      "${config.ldryt-infra.dns.records.mailserver}:11334"
      "${config.ldryt-infra.dns.records.mailserver}:143"
      "${config.ldryt-infra.dns.records.mailserver}:110"
    ];
  };
}
