{ config, ... }:
let
  obfs4Port = 34444;
  metricsPort = 9035;
in
{
  imports = [ ../../../modules/tor-bridge.nix ];

  services.tor.settings = {
    ORPort = [ 34443 ];
    ServerTransportListenAddr = "obfs4 0.0.0.0:${toString obfs4Port}";
    MetricsPort = "127.0.0.1:${toString metricsPort}";
    MetricsPortPolicy = "accept 127.0.0.1";
  };

  services.prometheus.scrapeConfigs = [
    {
      job_name = "tor-bridge";
      static_configs = [
        {
          targets = [ "127.0.0.1:${toString metricsPort}" ];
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

  networking.firewall.allowedTCPPorts = [ obfs4Port ];
}
