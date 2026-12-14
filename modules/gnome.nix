{ lib, pkgs, ... }:
{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  programs.dconf.profiles.gdm.databases = lib.mkBefore [
    {
      settings."org/gnome/login-screen".enable-fingerprint-authentication = false;
      lockAll = true;
    }
  ];

  environment.gnome.excludePackages = with pkgs; [
    epiphany
    gnome-console
  ];
  programs.nautilus-open-any-terminal.enable = true;

  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  ldryt-infra.persist.directories = [
    "/var/lib/AccountsService"
    {
      directory = "/var/lib/colord";
      user = "colord";
      group = "colord";
      mode = "0700";
    }
    {
      directory = "/var/lib/boltd";
      mode = "0700";
    }
  ];

  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-gnome3;
    enableSSHSupport = false;
  };
}
