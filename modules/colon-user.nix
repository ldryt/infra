{ config, pkgs, ... }:
{
  users.groups.colon = { };
  users.users.colon = {
    description = "OpenTofu deployment account";
    isSystemUser = true;
    group = "colon";
    extraGroups = [ "wheel" ];
    shell = pkgs.bashInteractive;
    openssh.authorizedKeys.keyFiles = [ ../hosts/${config.networking.hostName}/ssh/colon.pub ];
  };

  services.openssh.extraConfig = ''
    Match User colon
        PermitTTY no
    Match All
  '';

  nix.settings.trusted-users = [ "colon" ];
  security.sudo.extraRules = [
    {
      users = [ "colon" ];
      commands = [
        {
          command = "ALL";
          options = [ "NOPASSWD" ];
        }
      ];
    }
  ];
}
