{ lib, ... }:
with lib;
{
  options = {
    ldryt-infra.dns.zone = mkOption {
      type = types.str;
      default = "ldryt.dev";
    };
    ldryt-infra.dns.records = mkOption {
      type = types.attrsOf types.str;
      default = { };
    };
  };
  config =
    let
      dns = builtins.fromJSON (builtins.readFile ../dns.json);

      recordsByZone = mapAttrs (
        zone: services: mapAttrs (_: service: "${service.subname}.${zone}") services
      ) dns.zones;

      allRecords = foldl' (acc: zoneRecords: acc // zoneRecords) { } (attrValues recordsByZone);
    in
    {
      ldryt-infra.dns.records = allRecords;
    };
}
