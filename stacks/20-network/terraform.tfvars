# Spoke api ada di Korea Central (region lain dari hub East Asia), tersambung ke hub lewat global VNet peering.

vnets = {
  "hub" = {
    name                  = "vnet-kopi-hub"
    resource_group_name   = "rg-kopi-hub"
    location              = "eastasia"
    address_space         = ["10.40.0.0/24"]
    private_dns_link_name = "link-dns-hub"
    subnets = {
      "AzureBastionSubnet" = { address_prefixes = ["10.40.0.0/26"] }
      "snet-nva"           = { address_prefixes = ["10.40.0.128/25"] }
    }
  }
  "spoke-web" = {
    name                  = "vnet-kopi-spoke-web"
    resource_group_name   = "rg-kopi-web"
    location              = "eastasia"
    address_space         = ["10.40.1.0/24"]
    private_dns_link_name = "link-dns-web"
    subnets = {
      "snet-spoke-web" = {
        address_prefixes             = ["10.40.1.0/28"]
        service_endpoints            = ["Microsoft.Storage"]
        service_endpoint_policy_keys = ["log"]
      }
    }
  }
  "spoke-api" = {
    name                  = "vnet-kopi-spoke-api"
    resource_group_name   = "rg-kopi-api"
    location              = "koreacentral"
    address_space         = ["10.40.2.0/24"]
    private_dns_link_name = "link-dns-api"
    subnets = {
      "snet-spoke-api" = { address_prefixes = ["10.40.2.0/28"] }
      "snet-spoke-db"  = { address_prefixes = ["10.40.2.16/28"] }
    }
  }
}

application_security_groups = {
  "nva"  = { name = "asg-kopi-nva", resource_group_name = "rg-kopi-hub", location = "eastasia" }
  "web"  = { name = "asg-kopi-web", resource_group_name = "rg-kopi-web", location = "eastasia" }
  "api"  = { name = "asg-kopi-api", resource_group_name = "rg-kopi-api", location = "koreacentral" }
  "data" = { name = "asg-kopi-data", resource_group_name = "rg-kopi-data", location = "koreacentral" }
}

# Pola tiap NSG: allow spesifik (500-599) lalu deny-vnet (4000) yang menimpa aturan default
# AllowVnetInBound/OutBound (65000). Hasilnya: semua trafik antar-VNet ditolak kecuali yang disebut.
network_security_groups = {
  "nva" = {
    name                = "nsg-kopi-nva"
    resource_group_name = "rg-kopi-hub"
    location            = "eastasia"
    subnets             = [{ vnet = "hub", subnet = "snet-nva" }]
    rules = {
      "allow-fwd-web-to-api-in"  = { priority = 500, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_range = "8080", source_asgs = ["web"], destination_address_prefix = "10.40.2.0/28" }
      "allow-bastionssh-in"      = { priority = 510, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_range = "22", source_address_prefix = "10.40.0.0/26", destination_asgs = ["nva"] }
      "deny-vnet-in"             = { priority = 4000, direction = "Inbound", access = "Deny", protocol = "*", destination_port_range = "*", source_address_prefix = "VirtualNetwork", destination_address_prefix = "VirtualNetwork" }
      "allow-fwd-web-to-api-out" = { priority = 500, direction = "Outbound", access = "Allow", protocol = "Tcp", destination_port_range = "8080", source_asgs = ["web"], destination_address_prefix = "10.40.2.0/28" }
      "deny-vnet-out"            = { priority = 4000, direction = "Outbound", access = "Deny", protocol = "*", destination_port_range = "*", source_address_prefix = "VirtualNetwork", destination_address_prefix = "VirtualNetwork" }
    }
  }
  "web" = {
    name                = "nsg-kopi-web"
    resource_group_name = "rg-kopi-web"
    location            = "eastasia"
    subnets             = [{ vnet = "spoke-web", subnet = "snet-spoke-web" }]
    rules = {
      "allow-loadbalancer-in"     = { priority = 500, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_ranges = ["80", "443"], source_address_prefix = "AzureLoadBalancer", destination_asgs = ["web"] }
      "allow-bastionssh-in"       = { priority = 510, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_range = "22", source_address_prefix = "10.40.0.0/26", destination_asgs = ["web"] }
      "allow-internet-http-to-lb" = { priority = 520, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_range = "80", source_address_prefix = "Internet", destination_asgs = ["web"] }
      "deny-vnet-in"              = { priority = 4000, direction = "Inbound", access = "Deny", protocol = "*", destination_port_range = "*", source_address_prefix = "VirtualNetwork", destination_address_prefix = "VirtualNetwork" }
      "allo-api-out"              = { priority = 500, direction = "Outbound", access = "Allow", protocol = "Tcp", destination_port_range = "8080", source_asgs = ["web"], destination_address_prefix = "10.40.2.0/28" }
      "deny-vnet-out"             = { priority = 4000, direction = "Outbound", access = "Deny", protocol = "*", destination_port_range = "*", source_address_prefix = "VirtualNetwork", destination_address_prefix = "VirtualNetwork" }
    }
  }
  "api" = {
    name                = "nsg-kopi-api"
    resource_group_name = "rg-kopi-api"
    location            = "koreacentral"
    subnets             = [{ vnet = "spoke-api", subnet = "snet-spoke-api" }]
    rules = {
      "allow-web-in"          = { priority = 500, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_range = "8080", source_address_prefix = "10.40.1.0/28", destination_asgs = ["api"] }
      "allow-loadbalancer-in" = { priority = 510, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_range = "8080", source_address_prefix = "AzureLoadBalancer", destination_asgs = ["api"] }
      "allow-bastionssh-in"   = { priority = 520, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_range = "22", source_address_prefix = "10.40.0.0/26", destination_asgs = ["api"] }
      "deny-vnet-in"          = { priority = 4000, direction = "Inbound", access = "Deny", protocol = "*", destination_port_range = "*", source_address_prefix = "VirtualNetwork", destination_address_prefix = "VirtualNetwork" }
      "allow-db-out"          = { priority = 500, direction = "Outbound", access = "Allow", protocol = "Tcp", destination_port_range = "5432", source_asgs = ["api"], destination_asgs = ["data"] }
      "allow-pe-stkopidata"   = { priority = 510, direction = "Outbound", access = "Allow", protocol = "Tcp", destination_port_range = "443", source_asgs = ["api"], destination_address_prefix = "10.40.2.5" }
      "deny-vnet-out"         = { priority = 4000, direction = "Outbound", access = "Deny", protocol = "*", destination_port_range = "*", source_address_prefix = "VirtualNetwork", destination_address_prefix = "VirtualNetwork" }
    }
  }
  "db" = {
    name                = "nsg-kopi-db"
    resource_group_name = "rg-kopi-data"
    location            = "koreacentral"
    subnets             = [{ vnet = "spoke-api", subnet = "snet-spoke-db" }]
    rules = {
      "allow-db-in"         = { priority = 500, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_range = "5432", source_asgs = ["api"], destination_asgs = ["data"] }
      "allow-bastionssh-in" = { priority = 510, direction = "Inbound", access = "Allow", protocol = "Tcp", destination_port_range = "22", source_address_prefix = "10.40.0.0/26", destination_asgs = ["data"] }
      "deny-vnet-in"        = { priority = 4000, direction = "Inbound", access = "Deny", protocol = "*", destination_port_range = "*", source_address_prefix = "VirtualNetwork", destination_address_prefix = "VirtualNetwork" }
      "deny-vnet-out"       = { priority = 4000, direction = "Outbound", access = "Deny", protocol = "*", destination_port_range = "*", source_address_prefix = "VirtualNetwork", destination_address_prefix = "VirtualNetwork" }
    }
  }
}

# Next hop = IP privat statis NVA (vm-nva01).
route_tables = {
  "web" = {
    name                = "rt-kopi-web"
    resource_group_name = "rg-kopi-web"
    location            = "eastasia"
    subnets             = [{ vnet = "spoke-web", subnet = "snet-spoke-web" }]
    routes = {
      "route-web-to-api" = { address_prefix = "10.40.2.0/24", next_hop_in_ip_address = "10.40.0.132" }
    }
  }
  "api" = {
    name                = "rt-kopi-api"
    resource_group_name = "rg-kopi-api"
    location            = "koreacentral"
    subnets             = [{ vnet = "spoke-api", subnet = "snet-spoke-api" }]
    routes = {
      "route-api-to-web" = { address_prefix = "10.40.1.0/24", next_hop_in_ip_address = "10.40.0.132" }
    }
  }
}

service_endpoint_policies = {
  "log" = {
    name                = "sep-kopi-log"
    resource_group_name = "rg-kopi-web"
    location            = "eastasia"
    definition_name     = "sep-kopi-log_Microsoft.Storage"
    storage_accounts    = [{ name = "stkopilog", resource_group_name = "rg-kopi-web" }]
  }
}

private_link_dns = {
  zone_name           = "privatelink.blob.core.windows.net"
  resource_group_name = "rg-kopi-api"
  links = {
    # Nama acak buatan wizard private endpoint di portal, dipertahankan supaya tidak dibuat ulang.
    "spoke-api" = { vnet = "spoke-api", name = "ekdhrzbnawbre" }
  }
}

internal_dns_zone = {
  name                = "kopi.internal"
  resource_group_name = "rg-kopi-dns"
}

# Mode hemat: NAT dan Bastion dimatikan di luar sesi. Ubah enabled = true lalu apply saat dibutuhkan.
nat_gateways = {
  "web" = {
    enabled             = false
    name                = "ng-kopi-web"
    public_ip_name      = "pip-ng-kopi-web"
    resource_group_name = "rg-kopi-web"
    location            = "eastasia"
    subnets             = [{ vnet = "spoke-web", subnet = "snet-spoke-web" }]
  }
  "api" = {
    enabled             = false
    name                = "ng-kopi-api"
    public_ip_name      = "pip-ng-kopi-api"
    resource_group_name = "rg-kopi-api"
    location            = "koreacentral"
    subnets = [
      { vnet = "spoke-api", subnet = "snet-spoke-api" },
      { vnet = "spoke-api", subnet = "snet-spoke-db" },
    ]
  }
}

bastion = {
  enabled             = false
  name                = "bas-kopi-hub"
  public_ip_name      = "pip-bas-kopi-hub"
  resource_group_name = "rg-kopi-hub"
  location            = "eastasia"
}
