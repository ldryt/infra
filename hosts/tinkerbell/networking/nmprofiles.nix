{
  config,
  lib,
  pkgs,
  ...
}:
let
  inherit (import ../../../modules/nmprofiles.nix { inherit lib; })
    mkWifi
    mkSaeWifi
    mkEapWifi
    mkWireguard
    ;
in
{
  sops.secrets."system/NetworkManager/profiles/env" = { };
  networking.networkmanager.ensureProfiles = {
    environmentFiles = [ config.sops.secrets."system/NetworkManager/profiles/env".path ];
    profiles = {
      wg_GNB = mkWireguard {
        name = "wg_GNB";
        ipv4Address = "192.168.27.65/32";
        privateKey = "$wg_GNB_PRIVATE_KEY";
        peerPubKey = "auwq1FbYBSiMBTktf105iLyIv6CRPIK5KGy9zvdVNhE=";
        endpoint = "$wg_GNB_ENDPOINT";
        allowedIPs = "0.0.0.0/0;192.168.27.64/27;192.168.0.0/24;";
        presharedKey = "$wg_GNB_PRESHARED_KEY";
        mtu = "1360";
      };
      wg_ORY = mkWireguard {
        name = "wg_ORY";
        ipv4Address = "192.168.27.65/32";
        privateKey = "$wg_ORY_PRIVATE_KEY";
        peerPubKey = "J+mdhyF9Qk4I7R7NbF++bGW6rNI7qQVx/DnrX5cihno=";
        endpoint = "$wg_ORY_ENDPOINT";
        allowedIPs = "0.0.0.0/0;192.168.27.64/27;192.168.1.0/24;";
        presharedKey = "$wg_ORY_PRESHARED_KEY";
        mtu = "1360";
      };
      LYS = mkWifi "$LYS_SSID" "$LYS_PWD" // {
        ipv4 = {
          method = "auto";
          dhcp-send-hostname = false;
        };
        ipv6 = {
          method = "auto";
          ip6-privacy = "2";
          dhcp-duid = "stable-uuid";
          dhcp-send-hostname = false;
        };
      };
      ANR = mkWifi "$ANR_SSID" "$ANR_PWD";
      MAKER = mkWifi "$MAKER_SSID" "$MAKER_PWD";
      VNO = mkWifi "$VNO_SSID" "$VNO_PWD";
      GNB = mkWifi "$GNB_SSID" "$GNB_PWD";
      ORY = mkSaeWifi "$ORY_SSID" "$ORY_PWD";
      MST = mkSaeWifi "$MST_SSID" "$MST_PWD";
      rosetta = mkWifi "rosetta" "$ROSETTA_PWD";
      tp420ia = mkWifi "tp420ia" "$TP420IA_PWD";
    }
    //
      lib.mapAttrs
        (
          name: region:
          mkWireguard {
            inherit name;
            ipv4Address = "10.129.91.56/32";
            ipv6Address = "fd7d:76ee:e68f:a993:e8c:b8cd:a814:4024/128";
            privateKey = "$wg_AMS_PRIVATE_KEY";
            presharedKey = "$wg_AMS_PRESHARED_KEY";
            peerPubKey = "PyLCXAQT8KkM4T+dUsOQfn+Ub3pGxfGlxkIApuig+hk=";
            endpoint = "${region}.vpn.airdns.org:1637";
            allowedIPs = "0.0.0.0/0;::/0";
            mtu = "1320";
          }
        )
        {
          wg_CH = "ch";
          wg_DE = "de";
          wg_EU = "europe";
          wg_NL = "nl";
          wg_SE = "se";
        }
    //
      lib.genAttrs
        [
          "IONIS"
          "Eduroam"
          "eduroam"
        ]
        (
          ssid:
          lib.recursiveUpdate (mkEapWifi ssid "$eduroam_ID" "$eduroam_PWD") {
            "802-1x" = {
              ca-cert = toString (
                pkgs.fetchurl {
                  url = "https://letsencrypt.org/certs/gen-y/root-yr.pem";
                  hash = "sha256-2KNL+132tKBZKwqc1rO5qTNb1DHLKsMiQ6spjLoky/I=";
                }
              );
              domain-match = "wifi.ionis-group.com";
            };
          }
        );
  };
}
