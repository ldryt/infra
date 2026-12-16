{ lib, pkgs, ... }:
let
  ips = builtins.fromJSON (builtins.readFile ../../ips.json);
  nic = "enp2s0f3u2u2";
in
{
  boot.kernel.sysctl."net.ipv6.conf.all.forwarding" = lib.mkForce 0;

  systemd.services.netconsole = {
    wantedBy = [ "multi-user.target" ];
    wants = [ "network-online.target" ];
    after = [ "network-online.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.kmod}/bin/modprobe netconsole netconsole=@192.168.1.2/${nic},6666@192.168.1.3/dc:a6:32:34:1a:d1";
      ExecStop = "${pkgs.kmod}/bin/modprobe -r netconsole";
    };
  };

  networking = {
    hostName = "domus";
    useNetworkd = true;
    nftables.tables.domus-forward = {
      family = "inet";
      content = ''
        chain forward {
          type filter hook forward priority filter + 1; policy drop;
          ct state established,related accept
          ct state new meta nfproto ipv4 iifname { "podman0", "podman1", "virbr0" } oifname "${nic}" accept
          counter drop
        }
      '';
    };
  };

  services.knot-resolver.enable = true;
  services.resolved.enable = false;

  systemd.network = {
    networks."10-lan" = {
      matchConfig.Name = nic;
      networkConfig.DHCP = "yes";
      address = [ "${ips.domus.ipv6}/128" ];
      dhcpV4Config.UseDNS = false;
      dhcpV6Config.UseDNS = false;
      ipv6AcceptRAConfig.UseDNS = false;
    };
    wait-online.extraArgs = [ "--interface=${nic}:routable" ];
  };
}
