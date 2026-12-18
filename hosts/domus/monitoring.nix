{ config, ... }:
{
  imports = [ ../../modules/monitoring/server.nix ];

  services.prometheus.scrapeConfigs = [
    {
      job_name = "clank";
      static_configs = [
        {
          targets = [ "192.168.1.3:44191" ];
          labels = {
            job = "nodes";
            instance = "clank";
            alert_host_down = "true";
          };
        }
      ];
    }
  ];

  ldryt-infra.monitoring.blackbox.targets.http_clank_api = [
    "https://${config.ldryt-infra.dns.records.pikvm-bobble}/api/info"
    "https://${config.ldryt-infra.dns.records.pikvm-domus}/api/info"
    "https://${config.ldryt-infra.dns.records.home-assistant}:48448/api/"
  ];
}
