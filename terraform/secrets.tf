data "sops_file" "secrets" {
  for_each = local.servers

  source_file = "${path.module}/../hosts/${each.key}/secrets.yaml"
}
