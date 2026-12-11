{
  config,
  lib,
  pkgs,
  ...
}:
let
  root = "/srv/mirrors";
  sync = name: args: {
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
  };
  services = {
    mirror-archlinux = sync "archlinux" "rsync://frankfurt.mirror.pkgbuild.com/packages/";
    mirror-termux = sync "termux" "--exclude=/termux-main-21/ rsync://packages.termux.dev/termux/";
  };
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

  services.nginx.virtualHosts.${config.ldryt-infra.dns.records.mirrors} = {
    forceSSL = true;
    enableACME = true;
    locations = {
      "/".return = "404";
      "/archlinux/".root = root;
      "/termux/".root = root;
    };
  };
}
