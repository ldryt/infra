{ config, lib, pkgs, ... }:
{
  sops.secrets."users/ldryt/hashedPassword".neededForUsers = true;
  users.users.ldryt = {
    uid = lib.mkDefault 1444;
    isNormalUser = true;
    hashedPasswordFile = config.sops.secrets."users/ldryt/hashedPassword".path;
    openssh.authorizedKeys.keyFiles = [ ../hosts/${config.networking.hostName}/ssh/ldryt.pub ];
  };

  security.sudo.extraConfig = "Defaults:ldryt timestamp_timeout=0";
  security.sudo.extraRules = [
    {
      users = [ "ldryt" ];
      commands = [
        {
          command = "ALL";
          options = [ "PASSWD" ];
        }
      ];
    }
  ];

  home-manager.users.ldryt.imports = [
    ../users/ldryt
    ../users/ldryt/remote.nix
  ];

  ldryt-infra.persist.directories = [
    {
      directory = "/home/ldryt";
      user = "ldryt";
      group = "users";
      mode = "0700";
    }
  ];

  programs.mosh.enable = true;
  programs.tmux.enable = true;

  systemd.services.ldryt-tmux = {
    description = "Start ldryt persistent tmux session";
    wantedBy = [ "multi-user.target" ];
    restartIfChanged = false;
    unitConfig.RequiresMountsFor = [ "/home/ldryt" ];
    serviceConfig = {
      Type = "oneshot";
      User = "ldryt";
      Group = "users";
      RemainAfterExit = true;
      ExecStart = pkgs.writeShellScript "start-ldryt-tmux" ''
        if ! ${pkgs.tmux}/bin/tmux has-session -t =remote 2>/dev/null; then
          ${pkgs.tmux}/bin/tmux new-session -d -s remote
        fi
      '';
    };
  };
}
