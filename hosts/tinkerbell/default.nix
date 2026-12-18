{ inputs, pkgs, ... }:
{
  _module.args.pkgs-pie = import inputs.nixpkgs-pie.inputs.nixpkgs {
    system = pkgs.stdenv.hostPlatform.system;
  };

  imports = [
    ../../modules/rclone.nix
    ./hardware
    ./networking
    ./users.nix
    ./locales.nix
    ./programs.nix

    ./services/docker.nix
    ./services/libvirt.nix

    ../../modules/gnome.nix
    ../../modules/geoclue.nix
    ../../modules/steam.nix
    ../../modules/nix-settings.nix

    ../../modules/dns.nix
    ../../modules/impermanence.nix
  ];

  nixpkgs.config.allowUnfree = true;

  boot.tmp.cleanOnBoot = true;

  sops.defaultSopsFile = ./secrets.yaml;
  ldryt-infra.rclone.mounts.scratchpad.umask = "0007";
  sops.age.keyFile = "/nix/persist/sops_age_tinkerbell.key";

  system.stateVersion = "23.05";
}
