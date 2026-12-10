locals {
  default_ssh_keys = [
    "04:78:a1:f2:ff:05:dc:73:4d:eb:7f:83:e3:b9:26:e2" # RethinkDB Shared SSH Key
  ]

  firewall_inbound_rules = [
    {
      protocol         = "tcp"
      port_range       = "22"
      source_addresses = ["0.0.0.0/0", "::/0"]
    },
    {
      protocol         = "tcp"
      port_range       = "80"
      source_addresses = ["0.0.0.0/0", "::/0"]
    },
    {
      protocol         = "tcp"
      port_range       = "443"
      source_addresses = ["0.0.0.0/0", "::/0"]
    }
  ]

  firewall_outbound_rules = [
    {
      protocol              = "tcp"
      port_range            = "53"
      destination_addresses = ["0.0.0.0/0", "::/0"]
    },
    {
      protocol              = "udp"
      port_range            = "53"
      destination_addresses = ["0.0.0.0/0", "::/0"]
    },
    {
      protocol              = "tcp"
      port_range            = "80"
      destination_addresses = ["0.0.0.0/0", "::/0"]
    },
    {
      protocol              = "tcp"
      port_range            = "443"
      destination_addresses = ["0.0.0.0/0", "::/0"]
    },
    {
      protocol              = "udp"
      port_range            = "123"
      destination_addresses = ["0.0.0.0/0", "::/0"]
    },
    {
      protocol              = "icmp"
      destination_addresses = ["0.0.0.0/0", "::/0"]
    },
  ]
}

module "download_server" {
  source = "../../modules/droplet"

  name     = "rethinkdb-download-server"
  region   = var.digitalocean_region
  size     = "s-2vcpu-4gb"
  ssh_keys = local.default_ssh_keys
  backups  = true
  tags     = ["production"]

  backup_policy = {
    plan    = "weekly"
    weekday = "SUN"
    hour    = 12
  }

  volumes = {
    nexus = {
      description = "Extra volume for the download server's blob store"
      size        = 100
      tags        = ["production"]
    }
  }

  firewall = {
    name           = "rethinkdb-download-server-firewall"
    inbound_rules  = local.firewall_inbound_rules
    outbound_rules = local.firewall_outbound_rules
  }
}

module "update_checker_server" {
  source = "../../modules/droplet"

  name     = "rethinkdb-update-server"
  region   = var.digitalocean_region
  size     = "s-1vcpu-1gb"
  ssh_keys = local.default_ssh_keys
  tags     = ["production"]

  firewall = {
    name           = "rethinkdb-update-server-firewall"
    inbound_rules  = local.firewall_inbound_rules
    outbound_rules = local.firewall_outbound_rules
  }
}
