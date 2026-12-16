{ lib, ... }:
let
  ips = builtins.fromJSON (builtins.readFile ../../ips.json);
in
{
  boot.kernel.sysctl."net.ipv6.conf.all.forwarding" = lib.mkForce 0;

  networking = {
    hostName = "domus";
    useNetworkd = true;
  };

  services.knot-resolver.enable = true;
  services.resolved.enable = false;

  systemd.network = {
    networks."10-lan" = {
      matchConfig.Name = "enp2s0f3u2u2";
      networkConfig.DHCP = "yes";
      address = [ "${ips.domus.ipv6}/128" ];
      dhcpV4Config.UseDNS = false;
      dhcpV6Config.UseDNS = false;
      ipv6AcceptRAConfig.UseDNS = false;
    };
    wait-online.extraArgs = [ "--interface=enp2s0f3u2u2:routable" ];
  };
}
