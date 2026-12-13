{
  config,
  lib,
  pkgs,
  ...
}:
let
  root = "/srv/mirrors";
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
      };
    }
  ) mirrors;
in
{
  imports = [ (import ./monitoring.nix { names = builtins.attrNames mirrors; }) ];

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

  services.nginx.virtualHosts.${host} = {
    forceSSL = true;
    enableACME = true;
    locations = {
      "/".return = "404";
      "/archlinux/".root = root;
      "/termux/".root = root;
    };
  };
}
