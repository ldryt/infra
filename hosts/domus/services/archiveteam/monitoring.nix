{ warrior }:
{ config, ... }:
let
  host = config.ldryt-infra.dns.records.archiveteam;
in
{
  ldryt-infra.monitoring.blackbox.targets.http_ok = [ "https://${host}/health" ];

  services.nginx.virtualHosts.${host}.locations = {
    "= /health".extraConfig = ''
      auth_request /internal/warrior-health;
      empty_gif;
    '';
    "= /internal/warrior-health" = {
      proxyPass = "${warrior}/index.html";
      extraConfig = ''
        internal;
        proxy_method GET;
        proxy_pass_request_headers off;
        proxy_pass_request_body off;
        proxy_set_header Content-Length "";
      '';
    };
  };
}
