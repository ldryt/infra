{ lib }:
let
  nameToUuid =
    with builtins;
    name:
    let
      h = hashString "md5" name;
    in
    "${substring 0 8 h}-${substring 8 4 h}-${substring 12 4 h}-${substring 16 4 h}-${substring 20 12 h}";
in
rec {
  mkWifi = ssid: psk: {
    connection = {
      id = ssid;
      uuid = nameToUuid ssid;
      type = "wifi";
    };
    wifi = { inherit ssid; };
    wifi-security = {
      key-mgmt = "wpa-psk";
      inherit psk;
    };
  };
  mkSaeWifi = ssid: psk: lib.recursiveUpdate (mkWifi ssid psk) { wifi-security.key-mgmt = "sae"; };
  mkEapWifi = ssid: id: pass: {
    "802-1x" = {
      eap = "peap";
      identity = id;
      password = pass;
      phase2-auth = "mschapv2";
    };
    connection = {
      id = ssid;
      uuid = nameToUuid ssid;
      type = "wifi";
    };
    wifi = { inherit ssid; };
    wifi-security.key-mgmt = "wpa-eap";
  };
  mkWireguard =
    {
      name,
      ipv4Address,
      ipv6Address ? null,
      privateKey,
      peerPubKey,
      endpoint,
      allowedIPs,
      presharedKey,
      mtu,
    }:
    {
      connection = {
        id = name;
        interface-name = name;
        type = "wireguard";
        autoconnect = false;
      };
      ipv4 = {
        address1 = ipv4Address;
        method = "manual";
      };
      ipv6 =
        if ipv6Address != null then
          {
            address1 = ipv6Address;
            method = "manual";
          }
        else
          {
            method = "disabled";
            routing-rule1 = "priority 100 from ::/0 type prohibit";
          };
      wireguard = {
        inherit mtu;
        private-key = privateKey;
      };
      "wireguard-peer.${peerPubKey}" = {
        allowed-ips = allowedIPs;
        inherit endpoint;
        preshared-key = presharedKey;
        preshared-key-flags = "0";
      };
    };
}
