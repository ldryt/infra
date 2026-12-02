{
  pkgs,
  config,
  lib,
  ...
}:
{
  imports = [
    ./immich.nix
    # ./paperless.nix
    ./grafana.nix
    ./pi.nix
  ];

  services.prometheus.exporters.postfix = lib.mkIf config.ldryt-infra.monitoring.enable {
    enable = true;
    listenAddress = config.ldryt-infra.monitoring.listenAddress;
  };
  ldryt-infra.monitoring.endpoints.postfix.port = config.services.prometheus.exporters.postfix.port;

  ldryt-infra.monitoring.blackbox.targets = {
    http_ok = [
      "https://${config.ldryt-infra.dns.records.mailserver-autoconfig}/mail/config-v1.1.xml"
    ];
    tcp_connect = [
      "${config.ldryt-infra.dns.records.mailserver}:25"
      "${config.ldryt-infra.dns.records.mailserver}:993"
      "${config.ldryt-infra.dns.records.mailserver}:465"
    ];
    tcp_fail = [
      "${config.ldryt-infra.dns.records.mailserver}:587"
      "${config.ldryt-infra.dns.records.mailserver}:4190"
      "${config.ldryt-infra.dns.records.mailserver}:11334"
      "${config.ldryt-infra.dns.records.mailserver}:143"
      "${config.ldryt-infra.dns.records.mailserver}:110"
    ];
  };

  sops.secrets."services/mailserver/users/ldryt/password" = { };
  sops.secrets."services/postfix/certs/acme/env" = { };

  ldryt-infra.persist.directories = [
    {
      directory = config.mailserver.storage.path;
      user = config.mailserver.storage.owner;
      group = config.mailserver.storage.group;
    }
    {
      directory = config.mailserver.indexDir;
      user = config.mailserver.storage.owner;
      group = config.mailserver.storage.group;
    }
    "/var/lib/postfix"
    {
      directory = config.services.redis.servers.rspamd.settings.dir;
      user = config.services.redis.servers.rspamd.user;
      group = config.services.redis.servers.rspamd.group;
    }
    {
      directory = config.mailserver.dkim.keyDirectory;
      user = "rspamd";
      group = "rspamd";
      mode = "0750";
    }
    {
      directory = "/var/lib/rspamd";
      user = "rspamd";
      group = "rspamd";
      mode = "0700";
    }
  ];

  security.acme.certs."${config.ldryt-infra.dns.records.mailserver}" = {
    dnsProvider = "desec";
    environmentFile = config.sops.secrets."services/postfix/certs/acme/env".path;
    group = config.services.postfix.group;
  };

  services.dovecot2.settings."service anvil"."unix_listener anvil-connect-limit".group =
    config.mailserver.storage.group;

  mailserver = {
    enable = true;
    stateVersion = 3;
    fqdn = "${config.ldryt-infra.dns.records.mailserver}";
    domains = [
      "ldryt.dev"
      "lucasladreyt.eu"
    ];

    accounts = {
      "ldryt@ldryt.dev" = {
        hashedPasswordFile = config.sops.secrets."services/mailserver/users/ldryt/password".path;
        aliases = [
          "hello@ldryt.dev"
          "security@ldryt.dev"
          "postmaster@ldryt.dev"
        ];
      };
      "ldryt@lucasladreyt.eu" = {
        hashedPasswordFile = config.sops.secrets."services/mailserver/users/ldryt/password".path;
        aliases = [
          "hello@lucasladreyt.eu"
          "security@lucasladreyt.eu"
          "postmaster@lucasladreyt.eu"
        ];
      };
    };

    x509.useACMEHost = "${config.ldryt-infra.dns.records.mailserver}";

    dkim.defaults.keyLength = 4096;

    fullTextSearch = {
      enable = true;
      autoIndex = true;
    };
    indexDir = "/var/lib/dovecot/indices";
  };

  security.acme.acceptTerms = true;
  security.acme.defaults.email = lib.mkForce "security@ldryt.dev";

  services.knot-resolver.enable = true;
  services.rspamd.locals."options.inc".text = ''
    dns {
      nameserver = "127.0.0.1";
    }
  '';

  sops.secrets."backups/restic/repos/mailserver/password" = { };
  ldryt-infra.backups.repos.mailserver = {
    passwordFile = config.sops.secrets."backups/restic/repos/mailserver/password".path;
    paths = [
      config.mailserver.storage.path
      config.mailserver.dkim.keyDirectory
    ];
  };

  # https://autoconfig.ldryt.dev/mail/config-v1.1.xml
  services.nginx.virtualHosts."${config.ldryt-infra.dns.records.mailserver-autoconfig}" = {
    enableACME = true;
    forceSSL = true;
    locations."= /mail/config-v1.1.xml".alias = pkgs.writeText "autoconfig.xml" ''
      <?xml version="1.0" encoding="UTF-8"?>
      <clientConfig version="1.1">
        <emailProvider id="ldryt.dev">
          <domain>ldryt.dev</domain>
          <domain>lucasladreyt.eu</domain>
          <displayName>ldryt.dev Mail</displayName>
          <displayNameShort>ldryt.dev</displayNameShort>
          <incomingServer type="imap">
            <hostname>mx.ldryt.dev</hostname>
            <port>993</port>
            <socketType>SSL</socketType>
            <username>%EMAILADDRESS%</username>
            <authentication>password-cleartext</authentication>
          </incomingServer>
          <outgoingServer type="smtp">
            <hostname>mx.ldryt.dev</hostname>
            <port>465</port>
            <socketType>SSL</socketType>
            <username>%EMAILADDRESS%</username>
            <authentication>password-cleartext</authentication>
          </outgoingServer>
          <documentation url="https://ldryt.dev">
            <descr lang="en">ldryt.dev mail configuration</descr>
          </documentation>
        </emailProvider>
      </clientConfig>
    '';
  };
}
