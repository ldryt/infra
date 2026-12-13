{
  config,
  lib,
  pkgs,
  ...
}:
let
  root = "/srv/mirrors";
  monitoring = config.ldryt-infra.monitoring.enable;
  metrics = "/var/lib/mirror-metrics";
  host = config.ldryt-infra.dns.records.mirrors;
  mirrors = {
    archlinux = "rsync://frankfurt.mirror.pkgbuild.com/packages/";
    termux = "--exclude=/termux-main-21/ rsync://packages.termux.dev/termux/";
  };
  services = lib.mapAttrs' (
    name: args:
    lib.nameValuePair "mirror-${name}" {
      startAt = "*-*-* 00/2:00:00";
      wants = [ "network-online.target" ];
      after = [ "network-online.target" ];
      unitConfig = {
        RequiresMountsFor = root;
        ConditionPathIsMountPoint = root;
      };
      serviceConfig = {
        Type = "oneshot";
        User = "mirrors";
        ProtectSystem = "strict";
        ReadWritePaths = [ "${root}/${name}" ];
        ExecStart = "${pkgs.rsync}/bin/rsync -rlptH --safe-links --delete-delay --delay-updates ${args} ${root}/${name}/";
      }
      // lib.optionalAttrs monitoring {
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
  ) mirrors;
in
{
  users.groups.mirrors = { };
  users.users.mirrors = {
    isSystemUser = true;
    group = "mirrors";
  };

  systemd = {
    inherit services;
    timers = lib.genAttrs (builtins.attrNames services) (_: {
      timerConfig = {
        RandomizedDelaySec = "45min";
        Persistent = true;
      };
    });
  };

  ldryt-infra.monitoring.blackbox.targets.http_ok = [
    "https://${host}/archlinux/lastsync"
    "https://${host}/termux/termux-main/dists/stable/InRelease"
  ];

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
            ) (builtins.attrNames mirrors);
          }
        ];
      }
    ))
  ];

  services.nginx.commonHttpConfig = "log_format mirror_bytes '$body_bytes_sent';";

  services.nginx.virtualHosts.${host} = {
    forceSSL = true;
    enableACME = true;
    extraConfig = "access_log syslog:server=unix:/run/systemd/journal/dev-log,tag=mirror_bytes,nohostname mirror_bytes;";
    locations = {
      "/".return = "404";
      "/archlinux/".root = root;
      "/termux/".root = root;
    };
  };
}
