{ inputs, ... }:
{
  imports = [
    ./hardware.nix
    ./services/pikvm
    ../../modules/server.nix
    ../../modules/colon-user.nix
    ../../modules/nginx.nix
    inputs.kvmd.nixosModules.kvmd
  ];

  ldryt-infra.persist.enable = false;

  system.stateVersion = "26.11";
}
