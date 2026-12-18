variable "state_passphrase" {
  sensitive = true
}

terraform {
  encryption {
    key_provider "pbkdf2" "state_encryption_passphrase" {
      passphrase = var.state_passphrase
    }
    method "aes_gcm" "state_encryption_method" {
      keys = key_provider.pbkdf2.state_encryption_passphrase
    }
    state {
      method   = method.aes_gcm.state_encryption_method
      enforced = true
    }
    plan {
      method   = method.aes_gcm.state_encryption_method
      enforced = true
    }
  }
  backend "local" {
    path = "tfstate.json.enc"
  }
  required_providers {
    sops = {
      source  = "carlpett/sops"
      version = "~> 1.4.0"
    }
    desec = {
      source  = "valodim/desec"
      version = "~> 0.6.1"
    }
  }
}

locals {
  dns = jsondecode(file("${path.module}/../dns.json"))
  ips = jsondecode(file("${path.module}/../ips.json"))
  dns_records = flatten([
    for zone, services in local.dns.zones : [
      for service, config in services : {
        service  = service
        fqdn     = "${config.subname}.${zone}"
        zone     = zone
        subname  = config.subname
        aliases  = lookup(config, "aliases", [])
        endpoint = local.dns.endpoints[config.endpoint]
      }
    ]
  ])
  mailserver_record = one([
    for r in local.dns_records : r
    if r.service == "mailserver"
  ])
  servers = {
    bobble = {
      id           = "bobble-2026-12-18"
      ip           = local.ips.bobble.lan.ipv4
      ssh_port     = 23274
      install_port = 22
      sops_file    = "${path.module}/../hosts/bobble/secrets.yaml"
      luks         = true
    }
    domus = {
      id        = "domus-2026-06-25"
      ip        = local.ips.domus.ipv4
      ssh_port  = 34971
      sops_file = "${path.module}/../hosts/domus/secrets.yaml"
      luks      = true
    }
  }
}

variable "desec_token" {
  type      = string
  sensitive = true
}

provider "sops" {}

provider "desec" {
  api_token = var.desec_token
}
