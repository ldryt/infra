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

  xdg.mimeApps = {
    enable = true;
    defaultApplications = {
      "inode/directory" = [ "org.gnome.Nautilus.desktop" ];
      "application/pdf" = [ "org.gnome.Papers.desktop" ];
      "text/plain" = [ "org.gnome.TextEditor.desktop" ];
      "text/calendar" = [ "org.gnome.Calendar.desktop" ];
      "image/jpeg" = [ "org.gnome.Loupe.desktop" ];
      "image/png" = [ "org.gnome.Loupe.desktop" ];
      "image/webp" = [ "org.gnome.Loupe.desktop" ];
      "video/mp4" = [ "org.gnome.Showtime.desktop" ];
      "video/quicktime" = [ "org.gnome.Showtime.desktop" ];
      "video/x-matroska" = [ "org.gnome.Showtime.desktop" ];
      "text/html" = [ "zen-beta.desktop" ];
      "application/xhtml+xml" = [ "zen-beta.desktop" ];
      "x-scheme-handler/http" = [ "zen-beta.desktop" ];
      "x-scheme-handler/https" = [ "zen-beta.desktop" ];
      "x-scheme-handler/about" = [ "zen-beta.desktop" ];
      "x-scheme-handler/mailto" = [ "net.donnybeelo.Convey.desktop" ];
      "x-scheme-handler/unknown" = [ "zen-beta.desktop" ];
    };
  };

  programs.home-manager.enable = true;

  sops = {
    defaultSymlinkPath = "${config.home.homeDirectory}/.sops/secrets";
    defaultSecretsMountPoint = "${config.home.homeDirectory}/.sops/secrets.d";
  };
}
