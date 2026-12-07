{ pkgs, ... }:
{
  services.dnsproxy = {
    enable = true;
    settings = {
      listen-addrs = [ "127.0.0.2" ];
      # DoH stamp for https://freedns.controld.com/x-hagezi-pro
      upstream = [ "sdns://AgAAAAAAAAAAAAAUZnJlZWRucy5jb250cm9sZC5jb20NL3gtaGFnZXppLXBybw" ];
      # Encrypted bootstrap to avoid /etc/resolv.conf
      bootstrap = [
        "https://76.76.2.11/p0"
        "https://76.76.10.11/p0"
      ];
      # NetworkManager forwards to the network default DNS
      fallback = [ "127.0.0.1" ];
      timeout = "2s";
    };
  };

  networking = {
    resolvconf.enable = false;
    networkmanager = {
      dns = "dnsmasq";
      dispatcherScripts = [
        {
          source = pkgs.writeShellScript "controld-network-change" ''
            case "$2" in
              up|vpn-up|vpn-down)
                ${pkgs.systemd}/bin/systemctl --no-block try-restart dnsproxy.service
                ;;
            esac
          '';
        }
      ];
    };
  };

  environment.etc."resolv.conf".text = "nameserver 127.0.0.2\n";
}
