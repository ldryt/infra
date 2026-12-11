{ lib, ... }:
{
  imports = [ ./monitoring.nix ];

  virtualisation.podman.enable = true;
  virtualisation.oci-containers = {
    backend = lib.mkDefault "podman";
    containers.archiveteam-warrior = {
      # renovate: datasource=docker depName=atdr.meo.ws/archiveteam/warrior-dockerfile
      image = "atdr.meo.ws/archiveteam/warrior-dockerfile:latest@sha256:bf745f5437ba5b05140dc59517f9f6b43fcf6f46059a6c8753837b2cac6f1ceb";
      environment.SELECTED_PROJECT = lib.mkDefault "auto";
      ports = [ "127.0.0.1:8001:8001" ];
      volumes = [ "/mnt/archiveteam/projects:/home/warrior/data/projects" ];
    };
  };

  systemd.services.podman-archiveteam-warrior = {
    unitConfig.RequiresMountsFor = [ "/mnt/archiveteam/projects" ];
    preStart = "mkdir -p /mnt/archiveteam/projects";
  };
}
