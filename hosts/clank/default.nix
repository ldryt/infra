{ ... }:
{
  imports = [
    ./hardware.nix
    ../../modules/server.nix
    ../../modules/colon-user.nix
  ];

  ldryt-infra.persist.enable = false;

  system.stateVersion = "26.11";
}
