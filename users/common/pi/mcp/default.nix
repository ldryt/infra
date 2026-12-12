{
  config,
  lib,
  pkgs,
  ...
}:
{
  options.ldryt-infra.pi.mcpServers = lib.mkOption {
    type = lib.types.attrsOf (lib.types.attrsOf (pkgs.formats.json { }).type);
    default = { };
  };

  config.home.file.".pi/agent/mcp.json".text = builtins.toJSON {
    inherit (config.ldryt-infra.pi) mcpServers;
  };
}
