{
  inputs,
  pkgs,
  osConfig,
  ...
}:
{
  imports = [
    ./check-sources.nix
    ./hashline
    ./mcp.nix
    ./nix-tools.nix
    ./notify.nix
    ./playwright.nix
    ./subscription-usage
    ./task-files.nix
    ./web-search
  ];

  home.sessionVariables.PI_OFFLINE = "1";

  home.packages = [ inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.default ];

  home.persistence.${osConfig.ldryt-infra.persist.path}.directories = [
    {
      directory = ".pi/agent";
      mode = "0700";
    }
  ];
}
