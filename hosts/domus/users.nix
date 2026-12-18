{ config, inputs, ... }:
{
  home-manager.sharedModules = [ inputs.sops-nix.homeManagerModules.sops ];
  home-manager.users.colon = {
    sops.defaultSopsFile = ../../users/colon/secrets/domus.yaml;
    sops.age.keyFile = "/nix/persist/sops_age_colon_domus.key";
  };

  ldryt-infra.users.colon.enable = true;
  users.users.colon.openssh.authorizedKeys.keyFiles = [ ./ssh/colon.pub ];

  services.openssh.extraConfig = ''
    Match User colon
        DisableForwarding no
        AllowTcpForwarding yes
        GatewayPorts no
    Match All
  '';

  users.users.ldryt.extraGroups = [ "syncthing" ];
}
