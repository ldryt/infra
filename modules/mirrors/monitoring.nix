{ names }:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  monitoring = config.ldryt-infra.monitoring.enable;
  metrics = "/var/lib/mirror-metrics";
  host = config.ldryt-infra.dns.records.mirrors;
in
{
  ldryt-infra.monitoring.blackbox.targets.http_ok = [
    "https://${host}/archlinux/lastsync"
    "https://${host}/termux/termux-main/dists/stable/InRelease"
  ];

  systemd.services = lib.mkIf monitoring (
    lib.listToAttrs (
      map (
        name:
        lib.nameValuePair "mirror-${name}" {
          serviceConfig = {
            StateDirectory = baseNameOf metrics;
            ExecStartPost = pkgs.writeShellScript "record-mirror-${name}-sync" ''
              set -eu
              umask 022
              now=$(${pkgs.coreutils}/bin/date +%s)
              file="$STATE_DIRECTORY/${name}.prom"
              {
                echo '# HELP mirror_sync_last_success_timestamp_seconds Unix time of the last successful local rsync.'
                echo '# TYPE mirror_sync_last_success_timestamp_seconds gauge'
                printf 'mirror_sync_last_success_timestamp_seconds{mirror="${name}"} %s\n' "$now"
              } > "$file.tmp"
              ${pkgs.coreutils}/bin/mv "$file.tmp" "$file"
            '';
          };
        }
      ) names
    )
  );

  services.prometheus.exporters.node.extraFlags = lib.mkIf monitoring [
    "--collector.textfile.directory=${metrics}"
  ];
  ldryt-infra.persist.directories = lib.mkIf monitoring [
    {
      directory = metrics;
      user = "mirrors";
      group = "mirrors";
    }
  ];
  services.prometheus.ruleFiles = lib.mkIf monitoring [
    (pkgs.writeText "mirror.rules.json" (
      builtins.toJSON {
        groups = [
          {
            name = "mirrors";
            rules = lib.concatMap (
              name:
              let
                lastSuccess = ''mirror_sync_last_success_timestamp_seconds{job="nodes",mirror="${name}"}'';
                nodeUp = ''(up{job="nodes",instance="${config.networking.hostName}"} == 1)'';
              in
              [
                {
                  alert = "MirrorSyncStale";
                  expr = "((time() - ${lastSuccess}) > 14400) and on (job, instance) ${nodeUp}";
                  "for" = "10m";
                  annotations.summary = "No successful mirror-${name}.service sync in the last 4h. Check its journal and rsync upstream.";
                }
                {
                  alert = "MirrorSyncUnknown";
                  expr = "${nodeUp} unless on (job, instance) ${lastSuccess}";
                  "for" = "4h";
                  labels.mirror = name;
                  annotations.summary = "No mirror-${name}.service sync timestamp for 4h. Check the timer, unit journal and node exporter.";
                }
              ]
            ) names;
          }
        ];
      }
    ))
  ];

  services.nginx.commonHttpConfig = "log_format mirror_bytes '$body_bytes_sent';";
  services.nginx.virtualHosts.${host}.extraConfig =
    "access_log syslog:server=unix:/run/systemd/journal/dev-log,tag=mirror_bytes,nohostname mirror_bytes;";
}
