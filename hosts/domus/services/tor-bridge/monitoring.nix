{ obfs4Port }:
{ config, ... }:
let
  metricsPort = "127.0.0.1:9035";
in
{
  services.tor.settings = {
    MetricsPort = metricsPort;
    MetricsPortPolicy = "accept 127.0.0.1";
  };

  services.prometheus.scrapeConfigs = [
    {
      job_name = "tor-bridge";
      static_configs = [
        {
          targets = [ metricsPort ];
          labels.instance = config.networking.hostName;
        }
      ];
      metric_relabel_configs = [
        {
          source_labels = [ "__name__" ];
          regex = "tor_relay_traffic_bytes";
          target_label = "__name__";
          replacement = "tor_relay_traffic_bytes_total";
        }
      ];
    }
  ];

  ldryt-infra.monitoring.blackbox.targets.tcp_bridge = [ "127.0.0.1:${toString obfs4Port}" ];
}
