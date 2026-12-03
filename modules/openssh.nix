{ ... }:
{
  services.openssh = {
    enable = true;
    openFirewall = true;
    hostKeys = [
      {
        type = "mldsa44-ed25519";
        path = "/etc/ssh/ssh_host_mldsa44_ed25519_key";
      }
    ];
    settings = {
      KexAlgorithms = [ "mlkem768x25519-sha256" ];
      HostKeyAlgorithms = "ssh-mldsa44-ed25519";
      PubkeyAcceptedAlgorithms = "ssh-mldsa44-ed25519";
      Ciphers = [
        "chacha20-poly1305@openssh.com"
        "aes256-gcm@openssh.com"
      ];
      AuthenticationMethods = "publickey";
      PasswordAuthentication = false;
      KbdInteractiveAuthentication = false;
      PermitRootLogin = "no";
      DisableForwarding = true;
      AllowTcpForwarding = "no";
      AllowAgentForwarding = false;
      AllowStreamLocalForwarding = "no";
      X11Forwarding = false;
    };
  };

  ldryt-infra.persist.files = [ "/etc/ssh/ssh_host_mldsa44_ed25519_key" ];

  # https://ghostty.org/docs/help/terminfo
  environment.enableAllTerminfo = true;
}
