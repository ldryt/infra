let
  obfs4Port = 34444;
in
{
  imports = [ ../../../modules/tor-bridge.nix ];

  services.tor.settings = {
    ORPort = [ 34443 ];
    ServerTransportListenAddr = "obfs4 0.0.0.0:${toString obfs4Port}";
  };

  networking.firewall.allowedTCPPorts = [ obfs4Port ];
}
