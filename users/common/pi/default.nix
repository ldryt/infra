{
  inputs,
  pkgs,
  ...
}:
{
  imports = [
    ./hashline
    ./mcp.nix
    ./notify.nix
    ./playwright.nix
    ./subscription-usage
    ./web-search
  ];

  home.sessionVariables.PI_OFFLINE = "1";

  home.packages = [ inputs.pi.packages.${pkgs.stdenv.hostPlatform.system}.default ];
}
