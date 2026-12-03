{ ... }:
let
  bckpDir = "/mnt/restic-backups";
  bckpUser = "restic-backups";
in
{
  fileSystems."${bckpDir}" = {
    device = "/dev/disk/by-uuid/9b37793d-5610-4f94-a421-cbe6898df45f";
    fsType = "btrfs";
    options = [
      "defaults"
      "nofail"
    ];
  };

  users.groups."${bckpUser}" = { };
  users.users."${bckpUser}" = {
    isSystemUser = true;
    group = bckpUser;
    uid = 1442;
    openssh.authorizedKeys.keyFiles = [ ../ssh/restic-backups.pub ];
  };

  services.openssh.extraConfig = ''
    Match User ${bckpUser}
        ForceCommand internal-sftp
        ChrootDirectory ${bckpDir}
  '';
}
