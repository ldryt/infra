{ config, pkgs, ... }:
{
  environment.systemPackages = [
    pkgs.powertop
    pkgs.sysstat
    config.boot.kernelPackages.turbostat
  ];

  services.power-profiles-daemon.enable = true;

  services.logind.settings.Login = {
    HandlePowerKey = "suspend-then-hibernate";
    HandlePowerKeyLongPress = "poweroff";
    PowerKeyIgnoreInhibited = true;
    HandleLidSwitch = "suspend-then-hibernate";
    HandleLidSwitchDocked = "ignore";
    LidSwitchIgnoreInhibited = true;
  };

  systemd.services.systemd-suspend.serviceConfig.ExecStart = [
    ""
    "${config.systemd.package}/lib/systemd/systemd-sleep suspend-then-hibernate"
  ];

  systemd.sleep.settings.Sleep = {
    HibernateDelaySec = "30m";
  };

  systemd.tmpfiles.rules = [ "w /sys/power/image_size - - - - 0" ];

  services.upower = {
    enable = true;
    percentageLow = 20;
    percentageCritical = 15;
    percentageAction = 10;
    criticalPowerAction = "Hibernate";
  };

  services.udev.extraRules = ''
    SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="0", RUN+="${pkgs.power-profiles-daemon}/bin/powerprofilesctl set power-saver"
    SUBSYSTEM=="power_supply", ATTR{type}=="Mains", ATTR{online}=="1", RUN+="${pkgs.power-profiles-daemon}/bin/powerprofilesctl set performance"
  '';
}
