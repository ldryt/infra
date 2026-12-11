{
  config,
  lib,
  pkgs,
  ...
}:
{
  config = lib.mkIf config.ldryt-infra.monitoring.enable {
    services.prometheus.exporters.node.extraFlags = [
      "--collector.textfile.directory=/run/archiveteam-metrics"
    ];

    systemd.services.archiveteam-metrics = {
      serviceConfig = {
        Type = "oneshot";
        RuntimeDirectory = "archiveteam-metrics";
        RuntimeDirectoryPreserve = "yes";
      };
      script = ''
        file=$RUNTIME_DIRECTORY/archiveteam.prom
        if pid=$(${config.virtualisation.podman.package}/bin/podman inspect --format '{{.State.Pid}}' archiveteam-warrior 2>/dev/null) \
          && [ "$pid" -gt 0 ] \
          && read -r download upload < <(${pkgs.gawk}/bin/awk '$1 == "eth0:" { print $2, $10 }' "/proc/$pid/net/dev"); then
          {
            echo '# TYPE archiveteam_network_bytes_total counter'
            printf 'archiveteam_network_bytes_total{direction="%s"} %s\n' download "$download" upload "$upload"
          } > "$file.tmp"
          mv "$file.tmp" "$file"
        else
          rm -f "$file"
        fi
      '';
    };
    systemd.timers.archiveteam-metrics = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnBootSec = "1min";
        OnUnitActiveSec = "1min";
      };
    };
  };
}
