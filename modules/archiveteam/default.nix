{ lib, ... }:
{
  imports = [ ./monitoring.nix ];

  virtualisation.podman.enable = true;
  virtualisation.oci-containers = {
    backend = lib.mkDefault "podman";
    containers.archiveteam-warrior = {
      # renovate: datasource=docker depName=atdr.meo.ws/archiveteam/warrior-dockerfile
      image = "atdr.meo.ws/archiveteam/warrior-dockerfile:latest@sha256:5bd365a81be65760e98bdd72ad5fee4eeb06c756eac50ef39fba6d6120c117b7";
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
