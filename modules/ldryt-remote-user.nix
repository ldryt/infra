{ config, lib, ... }:
{
  sops.secrets."users/ldryt/hashedPassword".neededForUsers = true;
  users.users.ldryt = {
    uid = lib.mkDefault 1444;
    isNormalUser = true;
    linger = true;
    hashedPasswordFile = config.sops.secrets."users/ldryt/hashedPassword".path;
    openssh.authorizedKeys.keyFiles = [ ../hosts/${config.networking.hostName}/ssh/ldryt.pub ];
  };

  security.sudo.extraConfig = "Defaults:ldryt timestamp_timeout=0";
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

  home-manager.users.ldryt.imports = [
    ../users/ldryt
    ../users/ldryt/remote.nix
  ];

  ldryt-infra.persist.directories = [
    {
      directory = "/home/ldryt";
      user = "ldryt";
      group = "users";
      mode = "0700";
    }
  ];

  programs.mosh.enable = true;
}
