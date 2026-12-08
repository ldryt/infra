{
  inputs,
  pkgs,
  osConfig,
  ...
}:
{
  imports = [
    ./hashline
    ./long-tasks.nix
    ./mcp.nix
    ./notify.nix
    ./playwright.nix
    ./subscription-usage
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
