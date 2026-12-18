{
  hostName,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;
  pkgs-master = import inputs.nixpkgs-master {
    inherit system;
    config.allowUnfree = true;
  };
in
{
  imports = [
    inputs.sops-nix.nixosModules.sops
    inputs.impermanence.nixosModules.impermanence
    inputs.home-manager.nixosModules.home-manager
    ../modules/acme.nix
  ];

  _module.args = {
    inherit pkgs-master;
    pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
  };

  networking.hostName = hostName;
  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
  sops.defaultSopsFile = ./${hostName}/secrets.yaml;
  sops.age.keyFile = "/nix/persist/sops_age_${hostName}.key";

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs pkgs-master; };
    sharedModules = [
      inputs.sops-nix.homeManagerModules.sops
      ({ config, ... }: {
        sops.defaultSopsFile = ../users/${config.home.username}/secrets/${hostName}.yaml;
        sops.age.keyFile = "/nix/persist/sops_age_${config.home.username}_${hostName}.key";
      })
    ];
  };
}
