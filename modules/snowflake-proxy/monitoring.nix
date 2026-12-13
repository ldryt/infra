{ config, lib, ... }:
let
  monitoring = config.ldryt-infra.monitoring;
  metricsPort = 9999;
in
{
  config = lib.mkIf monitoring.enable {
    services.snowflake-proxy.extraFlags = lib.mkAfter [
      "-metrics"
      "-metrics-address=${monitoring.listenAddress}"
      "-metrics-port=${toString metricsPort}"
    ];

    ldryt-infra.monitoring.endpoints.snowflake = {
      port = metricsPort;
      metricsPath = "/internal/metrics";
    };
  };
}
