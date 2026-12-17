{ inputs, ... }:
{
  system = "x86_64-linux";
  modules = [
    inputs.nixarr.nixosModules.default
    inputs.mailserver.nixosModules.mailserver
  ];
}
