{ config, inputs, ... }:
{
  home-manager.sharedModules = [ inputs.sops-nix.homeManagerModules.sops ];
  home-manager.users = {
    ldryt = {
      sops.defaultSopsFile = ../../users/ldryt/secrets/domus.yaml;
      sops.age.keyFile = "/nix/persist/sops_age_ldryt_domus.key";
    };
    colon = {
      sops.defaultSopsFile = ../../users/colon/secrets/domus.yaml;
      sops.age.keyFile = "/nix/persist/sops_age_colon_domus.key";
    };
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

  ldryt-infra.users.ldryt-remote.enable = true;
  users.users.ldryt.openssh.authorizedKeys.keyFiles = [ ./ssh/ldryt.pub ];

  sops.secrets."users/ldryt/hashedPassword".neededForUsers = true;
  users.users.ldryt = {
    extraGroups = [ "syncthing" ];
    hashedPassword = null;
    hashedPasswordFile = config.sops.secrets."users/ldryt/hashedPassword".path;
  };

  security.sudo.extraRules = [
    {
      users = [ "ldryt" ];
      commands = [
        {
          command = "ALL";
          options = [ "PASSWD" ];
        }
      ];
    }
  ];
}
