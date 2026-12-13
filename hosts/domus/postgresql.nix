{
  config,
  pkgs,
  ...
}:
{
  services.postgresql.package = pkgs.postgresql_18;
  services.postgresqlBackup.enable = true;

  ldryt-infra.persist.directories = [
    {
      directory = config.services.postgresql.dataDir;
      user = "postgres";
      group = "postgres";
    }
    {
      directory = config.services.postgresqlBackup.location;
      user = "postgres";
      group = "postgres";
    }
  ];
}
