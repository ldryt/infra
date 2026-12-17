{
  lib,
  modulesPath,
  pkgs,
  ...
}:
{
  imports = [
    ./disko.nix
    ../../../modules/secure-boot.nix

    (modulesPath + "/installer/scan/not-detected.nix")
  ];

  boot.kernel.sysctl."vm.swappiness" = 15;

  powerManagement.cpufreq.max = 1400000;
  boot.kernel.sysfs.devices.system.cpu.cpufreq.boost = false;

  # USB-C hub: UAS hangs and unreliable power management.
  boot.kernelParams = [
    "usb-storage.quirks=7825:a2a4:u,152d:0578:u,0bda:9210:u"
    "usbcore.autosuspend=-1"
  ];

  # HGST APM level 1 => drive goes brrrr.
  systemd.services.hgst-stable-apm = {
    description = "Disable aggressive power management on the HGST media disk";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecCondition = "${pkgs.coreutils}/bin/test -b /dev/disk/by-id/ata-HGST_HTS541010A9E680_JD100ACH198WYK";
      ExecStart = "${pkgs.hdparm}/bin/hdparm -B 254 /dev/disk/by-id/ata-HGST_HTS541010A9E680_JD100ACH198WYK";
    };
  };

  boot.binfmt = {
    emulatedSystems = [ "aarch64-linux" ];
    preferStaticEmulators = true;
  };

  boot = {
    initrd.availableKernelModules = [
      "nvme"
      "xhci_pci"
      "uas"
      "usb_storage"
    ];
    kernelModules = [
      "kvm-amd"
    ];

    loader.timeout = 10;
  };

  # To register password in TPM:
  # > sudo systemd-cryptenroll --tpm2-device=auto --tpm2-pcrs=0+2+7+12 --wipe-slot=tpm2 /dev/nvme0n1p2

  nixpkgs.hostPlatform = lib.mkDefault "x86_64-linux";
}
