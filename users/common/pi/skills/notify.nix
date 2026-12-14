{
  config,
  lib,
  pkgs,
  ...
}:
{
  sops.secrets."pi/mail/clearPassword" = { };

  programs.msmtp = {
    enable = true;
    configContent = ''
      account pi
      host mx.ldryt.dev
      port 465
      tls on
      tls_starttls off
      auth on
      user pi@ldryt.dev
      from pi@ldryt.dev
      set_to_header on
      passwordeval ${pkgs.coreutils}/bin/cat ${
        lib.escapeShellArg config.sops.secrets."pi/mail/clearPassword".path
      }
    '';
  };

  home.packages = [ pkgs.neomutt ];

  home.file.".pi/agent/notify.neomuttrc".text = ''
    set sendmail="${pkgs.msmtp}/bin/msmtp --account=pi"
    set sendmail_wait=0
    set from="pi@ldryt.dev"
    set use_from=yes
    set copy=no
  '';

  home.file.".pi/agent/skills/notify/SKILL.md".text = ''
    ---
    name: notify
    description: Use when asked to notify or email the user.
    ---

    ## Send email

    - Use `neomutt` with the Pi config shown below.
    - The recipient MUST be `ldryt@ldryt.dev`.
    - The body SHOULD be plain-text reStructuredText.
    - Attach files only when requested or needed to understand the message.

    ### Message only

    ```sh
    neomutt -n -F "$HOME/.pi/agent/notify.neomuttrc" -s 'Subject' -- ldryt@ldryt.dev < body.rst
    ```

    ### With attachments

    ```sh
    neomutt -n -F "$HOME/.pi/agent/notify.neomuttrc" -s 'Subject' -a /path/to/file1 /path/to/file2 -- ldryt@ldryt.dev < body.rst
    ```
  '';
}
