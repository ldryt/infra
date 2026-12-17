{ inputs, ... }:
{
  system = "x86_64-linux";
  modules = [
    inputs.lanzaboote.nixosModules.lanzaboote
    inputs.nixarr.nixosModules.default
    inputs.mailserver.nixosModules.mailserver
  ];
}
