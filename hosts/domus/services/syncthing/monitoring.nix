{ config, lib, ... }:
{
  services.prometheus.scrapeConfigs = lib.mkIf config.ldryt-infra.monitoring.enable [
    {
      job_name = "syncthing";
      static_configs = [
        {
          targets = [ config.services.syncthing.guiAddress ];
          labels.instance = config.networking.hostName;
        }
      ];
    }
  ];
}
