{ lib, ... }:
{
  imports = [ ./monitoring.nix ];

  virtualisation.podman.enable = true;
  virtualisation.oci-containers = {
    backend = lib.mkDefault "podman";
    containers.archiveteam-warrior = {
      # renovate: datasource=docker depName=atdr.meo.ws/archiveteam/warrior-dockerfile
      image = "atdr.meo.ws/archiveteam/warrior-dockerfile:latest@sha256:5f026fbbf17917f3e761aba3917274db97f4ee4c4bb9e825a027c8f09f39b7fc";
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
