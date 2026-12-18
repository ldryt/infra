{ hostName, inputs, lib, pkgs, ... }:
let
  system = pkgs.stdenv.hostPlatform.system;
  pkgs-master = import inputs.nixpkgs-master {
    inherit system;
    config.allowUnfree = true;
  };
in
{
  imports = [
    inputs.impermanence.nixosModules.impermanence
    ../modules/acme.nix
  ];

  _module.args = {
    inherit pkgs-master;
    pkgs-unstable = inputs.nixpkgs-unstable.legacyPackages.${system};
  };

  networking.hostName = hostName;
  boot.kernelPackages = lib.mkDefault pkgs.linuxPackages_latest;
}
