{
  inputs,
  config,
  lib,
  pkgs-unstable,
  ...
}:
{
  home-manager = {
    backupFileExtension = "backup";
    users.ldryt.imports = [ ../../users/ldryt/desktop.nix ];
    extraSpecialArgs = {
      inherit pkgs-unstable;
      firefox-addons = inputs.firefox-addons;
    };
  };

  # start GDM in parallel
  systemd.services.home-manager-ldryt.before = lib.mkForce [ "user@1000.service" ];
  systemd.services."user@1000" = {
    overrideStrategy = "asDropin";
    requires = [ "home-manager-ldryt.service" ];
  };

  users.users.ldryt = {
    description = "Lucas Ladreyt";
    extraGroups = [
      "wheel"
      "networkmanager"
      "disk"
      "vboxusers"
      "docker"
    ];
  };
  nix.settings.trusted-users = [ config.users.users.ldryt.name ];
}
