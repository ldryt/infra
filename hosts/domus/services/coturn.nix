{ lib, config, ... }:
let
  min-port = 10000;
  max-port = 20000;
  ips = builtins.fromJSON (builtins.readFile ../../../ips.json);
  tls-listening-port = 5349;
  realm = config.ldryt-infra.dns.records.coturn;
in
{
  networking.firewall = {
    allowedUDPPortRanges = [
      {
        from = min-port;
        to = max-port;
      }
    ];
    allowedTCPPorts = [
      tls-listening-port
    ];
  };

  sops.secrets."services/coturn/certs/acme/env" = { };
  security.acme.certs."${realm}" = {
    dnsProvider = "desec";
    environmentFile = config.sops.secrets."services/coturn/certs/acme/env".path;
    group = "turnserver";
  };

  services.coturn = {
    enable = true;
    inherit
      realm
      min-port
      max-port
      tls-listening-port
      ;

    lt-cred-mech = true;
    listening-ips = [ ips.domus.lan.ipv4 ];
    relay-ips = [ ips.domus.lan.ipv4 ];
    no-tcp = true;
    no-udp = true;
    no-tcp-relay = true;

    cert = "${config.security.acme.certs.${realm}.directory}/fullchain.pem";
    pkey = "${config.security.acme.certs.${realm}.directory}/key.pem";

    extraConfig = ''
      external-ip=${ips.domus.ipv4}/${ips.domus.lan.ipv4}
      ${lib.concatMapStringsSep "\n" (ip: "denied-peer-ip=${ip}") [
        "0.0.0.0-0.255.255.255"
        "10.0.0.0-10.255.255.255"
        "100.64.0.0-100.127.255.255"
        "127.0.0.0-127.255.255.255"
        "169.254.0.0-169.254.255.255"
        "172.16.0.0-172.31.255.255"
        "192.0.0.0-192.0.0.255"
        "192.0.2.0-192.0.2.255"
        "192.88.99.0-192.88.99.255"
        "192.168.0.0-192.168.255.255"
        "198.18.0.0-198.19.255.255"
        "198.51.100.0-198.51.100.255"
        "203.0.113.0-203.0.113.255"
        ips.domus.ipv4
      ]}
      no-multicast-peers
      user-quota=32
      total-quota=64
      max-bps=1000000
      bps-capacity=32000000
      fingerprint
      syslog
      verbose
    '';
  };
  sops.secrets."services/coturn/users".owner = "turnserver";
  systemd.services.coturn.serviceConfig.RestrictAddressFamilies = lib.mkForce [
    "AF_INET"
    "AF_UNIX"
    "AF_NETLINK"
  ];
  systemd.services.coturn.preStart = lib.mkAfter ''
    { echo ""; cat ${config.sops.secrets."services/coturn/users".path}; } >> /run/coturn/turnserver.cfg
  '';
}
