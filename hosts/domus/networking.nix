{ ... }:
{
  networking = {
    hostName = "domus";
    enableIPv6 = false;
    useNetworkd = true;
  };

  services.knot-resolver.enable = true;
  services.resolved.enable = false;

  systemd.network = {
    networks."99-ethernet-default-dhcp" = {
      dhcpV4Config.UseDNS = false;
      dhcpV6Config.UseDNS = false;
      ipv6AcceptRAConfig.UseDNS = false;
    };
    wait-online.extraArgs = [ "--interface=enp2s0f3u2u2:routable" ];
  };
}
