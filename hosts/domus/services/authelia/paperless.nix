{ config, ... }:
{
  sops.secrets."services/paperless/oidc/clientSecretDigest" = {
    owner = config.services.authelia.instances.main.user;
    restartUnits = [ "authelia-main.service" ];
  };

  services.authelia.instances.main.settings.identity_providers.oidc = {
    authorization_policies.paperless = {
      default_policy = "deny";
      rules = [
        {
          subject = [ "group:admin" ];
          policy = "two_factor";
        }
        {
          subject = [ "group:paperless" ];
          policy = "one_factor";
        }
      ];
    };
    clients = [
      {
        client_name = "Paperless on ${config.ldryt-infra.dns.records.paperless}";
        client_id = "Q5xpG-jGy_7PRvarnUef.VhlG7g0KI2R8Qdo6Pc2.wj.OQZAUzhkzrzsZjdUdOoS4F9SU7t9";
        client_secret = ''{{ secret "${
          config.sops.secrets."services/paperless/oidc/clientSecretDigest".path
        }" }}'';
        authorization_policy = "paperless";
        require_pkce = true;
        pkce_challenge_method = "S256";
        redirect_uris = [
          "https://${config.ldryt-infra.dns.records.paperless}/accounts/oidc/authelia/login/callback/"
        ];
        scopes = [
          "openid"
          "profile"
          "email"
          "groups"
        ];
      }
    ];
  };
}
