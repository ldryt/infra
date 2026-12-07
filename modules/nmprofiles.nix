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
{
  mkWifi = ssid: psk: {
    connection = {
      id = ssid;
      uuid = nameToUuid ssid;
      type = "wifi";
    };
    wifi = {
      mode = "infrastructure";
      inherit ssid;
    };
    wifi-security = {
      key-mgmt = "wpa-psk";
      inherit psk;
    };
  };
  mkSaeWifi = ssid: psk: {
    connection = {
      id = ssid;
      uuid = nameToUuid ssid;
      type = "wifi";
    };
    wifi = {
      mode = "infrastructure";
      inherit ssid;
    };
    wifi-security = {
      key-mgmt = "sae";
      inherit psk;
    };
  };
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
    wifi = {
      mode = "infrastructure";
      inherit ssid;
    };
    wifi-security = {
      auth-alg = "open";
      key-mgmt = "wpa-eap";
    };
  };
  mkWireguard =
    {
      name,
      ipv4Address ? null,
      ipv6Address ? null,
      privateKey,
      peerPubKey,
      endpoint,
      allowedIPs ? "0.0.0.0/0;",
      presharedKey ? null,
      mtu ? "1420",
      autoconnect ? false,
    }:
    {
      connection = {
        id = name;
        interface-name = name;
        type = "wireguard";
        inherit autoconnect;
      };
      ipv4 =
        if ipv4Address != null then
          {
            address1 = ipv4Address;
            method = "manual";
          }
        else
          {
            method = "disabled";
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
          };
      wireguard = {
        inherit mtu;
        private-key = privateKey;
      };
      "wireguard-peer.${peerPubKey}" = {
        allowed-ips = allowedIPs;
        inherit endpoint;
      }
      // (
        if presharedKey != null then
          {
            preshared-key = presharedKey;
            preshared-key-flags = "0";
          }
        else
          { }
      );
    };
}
