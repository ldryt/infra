{ ... }:
{
  imports = [
    ./impermanence.nix
    ./nix-settings.nix
    ./openssh.nix
    ./ldryt-remote-user.nix
  ];

  networking.useNetworkd = true;
  time.timeZone = "Europe/Paris";

  users.mutableUsers = false;
}
