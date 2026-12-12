{
  inputs,
  pkgs,
  osConfig,
  ...
}:
{
  imports = [
    ./packages/hashline
    ./packages/subscription-usage
    ./skills/check-sources.nix
    ./skills/nix-tools.nix
    ./skills/notify.nix
    ./skills/task-files.nix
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
