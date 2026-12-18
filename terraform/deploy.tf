locals {
  install_servers = { for name, server in local.servers : name => server if can(server.install) }
}

module "build" {
  for_each = local.servers
  source   = "github.com/nix-community/nixos-anywhere//terraform/nix-build"

  attribute = ".#nixosConfigurations.${each.key}.config.system.build.toplevel"
}

module "partitioner" {
  for_each = local.install_servers
  source   = "github.com/nix-community/nixos-anywhere//terraform/nix-build"

  attribute = ".#nixosConfigurations.${each.key}.config.system.build.diskoScript"
}

module "install" {
  for_each = local.install_servers
  source   = "github.com/nix-community/nixos-anywhere//terraform/install"

  instance_id       = each.value.install.id
  target_host       = each.value.ip
  target_port       = lookup(each.value.install, "port", each.value.ssh_port)
  ssh_private_key   = data.sops_file.secrets[each.key].data["nixos-anywhere.install.sshKey"]
  nixos_system      = module.build[each.key].result.out
  nixos_partitioner = module.partitioner[each.key].result.out
  build_on_remote   = true

  extra_files_script = "${path.module}/deploy-keys.sh"
  disk_encryption_key_scripts = lookup(each.value.install, "luks", false) ? [{
    path   = "/tmp/disk.key"
    script = "${path.module}/decrypt-luks-key.sh"
  }] : []

  extra_environment = merge(
    {
      SERVER_NAME     = each.key
      SERVER_SOPS_KEY = data.sops_file.secrets[each.key].data["nixos-anywhere.install.self-sops-key"]
    },
    lookup(each.value.install, "luks", false) ? {
      LUKS_PASSPHRASE   = data.sops_file.secrets[each.key].data["disko.luks.passphrase"]
      SECUREBOOT_BUNDLE = data.sops_file.secrets[each.key].data["secureboot.bundle"]
    } : {}
  )
}

module "rebuild" {
  for_each   = local.servers
  source     = "github.com/nix-community/nixos-anywhere//terraform/nixos-rebuild"
  depends_on = [module.install]

  nixos_system    = module.build[each.key].result.out
  target_user     = "colon"
  target_host     = each.value.ip
  target_port     = each.value.ssh_port
  ssh_private_key = data.sops_file.secrets[each.key].data["nixos-anywhere.deploy.colon.sshKey"]
}
