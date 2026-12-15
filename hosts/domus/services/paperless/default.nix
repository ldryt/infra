{ config, pkgs, ... }:
let
  cfg = config.services.paperless;
in
{
  sops.secrets = {
    "services/paperless/oidc/clientSecret" = { };
    "backups/restic/repos/paperless/password" = { };
  };
  sops.templates."paperless.env" = {
    owner = cfg.user;
    restartUnits = [
      "paperless-web.service"
      "paperless-task-queue.service"
    ];
    content = ''
      PAPERLESS_EMAIL_HOST_PASSWORD=${config.sops.placeholder."services/paperless/mail/clearPassword"}
      PAPERLESS_SOCIALACCOUNT_PROVIDERS='${
        builtins.toJSON {
          openid_connect = {
            SCOPE = [
              "openid"
              "profile"
              "email"
              "groups"
            ];
            OAUTH_PKCE_ENABLED = true;
            APPS = [
              {
                provider_id = "authelia";
                name = "Authelia";
                client_id = "Q5xpG-jGy_7PRvarnUef.VhlG7g0KI2R8Qdo6Pc2.wj.OQZAUzhkzrzsZjdUdOoS4F9SU7t9";
                secret = config.sops.placeholder."services/paperless/oidc/clientSecret";
                settings = {
                  server_url = "https://${config.ldryt-infra.dns.records.authelia}";
                  token_auth_method = "client_secret_basic";
                };
              }
            ];
          };
        }
      }'
    '';
  };

  fileSystems.${cfg.dataDir} = {
    device = "/dev/mapper/2a37-data";
    fsType = "btrfs";
    options = [
      "subvol=domus-paperless"
      "noatime"
      "nofail"
      "x-systemd.device-timeout=120s"
    ];
  };

  systemd.services.paperless-scheduler = {
    wantedBy = [ "mnt-paperless.mount" ];
    bindsTo = [ "mnt-paperless.mount" ];
  };
  systemd.services.paperless-task-queue.bindsTo = [ "paperless-scheduler.service" ];

  services.paperless = {
    enable = true;
    domain = config.ldryt-infra.dns.records.paperless;
    configureNginx = true;
    configureTika = true;
    dataDir = "/mnt/paperless";
    database.createLocally = true;
    environmentFile = config.sops.templates."paperless.env".path;
    tesseractLanguages = null;
    settings = {
      PAPERLESS_OCR_LANGUAGE = "eng+fra+nld+deu+rus+lit+ukr";

      PAPERLESS_PROXY_SSL_HEADER = [
        "HTTP_X_FORWARDED_PROTO"
        "https"
      ];

      PAPERLESS_APPS = "allauth.socialaccount.providers.openid_connect";
      PAPERLESS_SOCIAL_AUTO_SIGNUP = true;
      PAPERLESS_SOCIAL_ACCOUNT_SYNC_GROUPS = true;

      PAPERLESS_EMAIL_HOST = config.ldryt-infra.dns.records.mailserver;
      PAPERLESS_EMAIL_PORT = 465;
      PAPERLESS_EMAIL_HOST_USER = "paperless@ldryt.dev";
      PAPERLESS_EMAIL_USE_SSL = true;
    };
  };

  services.gotenberg =
    let
      # https://github.com/NixOS/nixpkgs/issues/598858
      conversionPkgs = import (builtins.fetchTarball {
        url = "https://releases.nixos.org/nixos/26.05/nixos-26.05.15885.d80303f81960/nixexprs.tar.zst";
        sha256 = "sha256-II7rloIL0khsQcH7Sym6bA0BwzdWmdboUrTLPbq8pxM=";
      }) { inherit (pkgs.stdenv.hostPlatform) system; };
    in
    {
      port = 3001;
      package = conversionPkgs.gotenberg;
      libreoffice.package = conversionPkgs.libreoffice;
    };

  services.nginx.virtualHosts.${cfg.domain}.enableACME = true;

  services.postgresqlBackup.databases = [ "paperless" ];
  ldryt-infra.backups.repos.paperless = {
    passwordFile = config.sops.secrets."backups/restic/repos/paperless/password".path;
    paths = [
      cfg.dataDir
      "${config.services.postgresqlBackup.location}/paperless.sql.gz"
    ];
    backupPrepareCommand = "${config.systemd.package}/bin/systemctl start postgresqlBackup-paperless.service";
  };
}
