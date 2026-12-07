{ config, osConfig, ... }:
{
  imports = [
    ../common/clang-format.nix
    ../common/c.nix
    ../common/vscode.nix
    ../common/zen-browser.nix
    ../common/ghostty.nix

    ./gnome.nix
    ./packages.nix
    ./firefox.nix
    ./thunderbird.nix
    ./syncthing.nix
  ];

  home.persistence.${osConfig.ldryt-infra.persist.path} = {
    inherit (osConfig.ldryt-infra.persist) enable;
    hideMounts = true;
    directories = [
      ".cache"
      ".config"
      ".gnupg"
      ".local/share"
      ".local/state"
      ".ssh"
      ".stmcube"
      ".stmcufinder"
      ".stm32cubemx"
      ".terraform.d"
      ".vagrant.d"
      "Documents"
      "Downloads"
      "Music"
      "Pictures"
      "STM32Cube"
      "STM32CubeIDE"
      "Videos"
    ];
  };

  programs.home-manager.enable = true;

  sops = {
    defaultSymlinkPath = "${config.home.homeDirectory}/.sops/secrets";
    defaultSecretsMountPoint = "${config.home.homeDirectory}/.sops/secrets.d";
  };
}
