{ ... }:
{
  imports = [
    ./hardware
    ../../modules/server.nix
    ../../modules/colon-user.nix
  ];

  services.openssh.ports = [ 23274 ];

  system.stateVersion = "26.11";
}
