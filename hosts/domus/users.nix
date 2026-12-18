{ ... }:
{
  imports = [ ../../modules/colon-user.nix ];

  users.users.ldryt.extraGroups = [ "syncthing" ];
}
