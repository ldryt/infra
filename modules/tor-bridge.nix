{
  services.tor = {
    enable = true;
    openFirewall = true;
    relay = {
      enable = true;
      role = "bridge";
    };
    settings = {
      BridgeDistribution = "settings";
      ExitRelay = false;
    };
  };

  ldryt-infra.persist.directories = [
    {
      directory = "/var/lib/tor";
      user = "tor";
      group = "tor";
      mode = "0700";
    }
  ];
}
