{ inputs, lib, ... }:
{
  imports = [ inputs.lanzaboote.nixosModules.lanzaboote ];

  boot.loader.efi.canTouchEfiVariables = true;
  # Lanzaboote replaces systemd-boot but inherits its options.
  boot.loader.systemd-boot = {
    enable = false;
    consoleMode = "auto";
  };
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/etc/secureboot";
    configurationLimit = lib.mkDefault 20;
  };

  ldryt-infra.persist.directories = [ "/etc/secureboot" ];
}
