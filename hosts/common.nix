{
  config,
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
  # Let mkDefault take precedence
  boot.kernelPackages = lib.mkOverride 1100 pkgs.linuxPackages_latest;
  boot.binfmt = lib.mkIf pkgs.stdenv.hostPlatform.isx86_64 {
    emulatedSystems = [ "aarch64-linux" ];
    preferStaticEmulators = true;
  };

  sops.defaultSopsFile = ./${hostName}/secrets.yaml;
  sops.age.keyFile = "/nix/persist/sops_age_${hostName}.key";
  sops.secrets."users/ldryt/hashedPassword".neededForUsers = true;
  sops.secrets."users/ldryt/ageKey" = {
    owner = "ldryt";
    mode = "0400";
  };

  users.mutableUsers = false;
  users.users.ldryt = {
    isNormalUser = true;
    hashedPasswordFile = config.sops.secrets."users/ldryt/hashedPassword".path;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    extraSpecialArgs = { inherit inputs pkgs-master; };
    sharedModules = [ inputs.sops-nix.homeManagerModules.sops ];
    users.ldryt = {
      imports = [ ../users/ldryt ];
      sops.defaultSopsFile = ../users/ldryt/secrets/${hostName}.yaml;
      sops.age.keyFile = config.sops.secrets."users/ldryt/ageKey".path;
    };
  };
}
