{ ... }:
{
  imports = [
    ./impermanence.nix
    ./nix-settings.nix
    ./openssh.nix
    ./ldryt-remote-user.nix
  ];

  networking.useNetworkd = true;
  time.timeZone = "UTC";

  users.mutableUsers = false;
}
