subnets = {
  "nva" = { name = "snet-nva", virtual_network_name = "vnet-kopi-hub", resource_group_name = "rg-kopi-hub" }
  "web" = { name = "snet-spoke-web", virtual_network_name = "vnet-kopi-spoke-web", resource_group_name = "rg-kopi-web" }
  "api" = { name = "snet-spoke-api", virtual_network_name = "vnet-kopi-spoke-api", resource_group_name = "rg-kopi-api" }
  "db"  = { name = "snet-spoke-db", virtual_network_name = "vnet-kopi-spoke-api", resource_group_name = "rg-kopi-api" }
}

application_security_groups = {
  "nva"  = { name = "asg-kopi-nva", resource_group_name = "rg-kopi-hub" }
  "web"  = { name = "asg-kopi-web", resource_group_name = "rg-kopi-web" }
  "api"  = { name = "asg-kopi-api", resource_group_name = "rg-kopi-api" }
  "data" = { name = "asg-kopi-data", resource_group_name = "rg-kopi-data" }
}

private_dns_zones = {
  "blob" = { name = "privatelink.blob.core.windows.net", resource_group_name = "rg-kopi-api" }
}

public_dns_zone = {
  name                = "kopi.vine.my.id"
  resource_group_name = "rg-kopi-dns"
  apex_lb             = "web"
}

ssh_public_key = {
  name                = "vm-web"
  resource_group_name = "rg-kopi-web"
  location            = "eastasia"
  public_key          = "ssh-rsa AAAAB3NzaC1yc2EAAAADAQABAAABgQDpkBvN6hStBifoP636/mjuSwd7ckDM8GtJfr0e0uzU5yeYXvG4Qz/d1+dSDibEnyg4bvPz9Mbxcd4B7/lG3W2hsr4vNETCg0pELlDys4DL3IBfZi7FmUS19jNm/WzlcYSIc7ubp8N+G06O4P+bZrNLIga3Sne8H4+iiLpW/BkudGhhEmAetGZ/U9SrF0aqQXkgftfu8SO4TG8px/lt4TfZprMvhFuIrkywvmte6jUREpjsT1yQ9jYE2BOo2h0uslIBnFfCGY3OjV5nN8TwZMvwhBvbjhHPUxEXN4b0eemEueqaIDXGvMBRLXMgf92yMUKy8dc/h1AfZiLWEx3TZmS64FL/eJbCRAdX4vNc8Pug4KYotGJqAvnR9RIZ+YIHusP/H+bh5sGlvTxlJy7vZxoKMRWxx2hd+2M8CEyGti4kFvFtzlj1w60RAG+yjQb0IAjlcznBeL6LTLsWvtx2JPb3O5OGNAbM7bQ+i7NNLfbkIYS0Ip+R3UlCRXISK8/T7cU= generated-by-azure"
}

# nic_name = nama buatan portal (dipertahankan agar NIC tidak dibuat ulang saat import).
virtual_machines = {
  "vm-nva01" = {
    resource_group_name   = "rg-kopi-hub"
    location              = "eastasia"
    subnet                = "nva"
    nic_name              = "vm-nva01382"
    private_ip_address    = "10.40.0.132" # next hop UDR, harus statis
    ip_forwarding_enabled = true          # R4: NVA meneruskan paket yang bukan untuk dirinya
    asgs                  = ["nva"]
  }
  "vm-web01" = {
    resource_group_name              = "rg-kopi-web"
    location                         = "eastasia"
    zone                             = "1"
    subnet                           = "web"
    nic_name                         = "vm-web0135_z1"
    system_assigned_identity_enabled = true
    asgs                             = ["web"]
    load_balancer                    = "web"
  }
  "vm-web02" = {
    resource_group_name              = "rg-kopi-web"
    location                         = "eastasia"
    zone                             = "2"
    subnet                           = "web"
    nic_name                         = "vm-web01570_z2"
    system_assigned_identity_enabled = true
    asgs                             = ["web"]
    load_balancer                    = "web"
  }
  "vm-api01" = {
    resource_group_name              = "rg-kopi-api"
    location                         = "koreacentral"
    subnet                           = "api"
    nic_name                         = "vm-api01967"
    system_assigned_identity_enabled = true
    asgs                             = ["api"]
    load_balancer                    = "api"
  }
  "vm-db01" = {
    resource_group_name          = "rg-kopi-data"
    location                     = "koreacentral"
    subnet                       = "db"
    nic_name                     = "vm-db01980"
    private_ip_address           = "10.40.2.20" # dirujuk DATABASE_URL di vm-api01
    os_disk_storage_account_type = "Premium_LRS"
    asgs                         = ["data"]
  }
}

load_balancers = {
  "web" = {
    name                = "lb-kopi-web"
    resource_group_name = "rg-kopi-web"
    location            = "eastasia"
    frontend_name       = "fe-web"
    public_ip           = { name = "pip-lb-kopi-web" }
    backend_pool_name   = "be-web"
    probe               = { name = "probe-health", protocol = "Http", port = 80, request_path = "/" }
    rules = {
      "rule-http-80" = { frontend_port = 80, backend_port = 80 }
    }
  }
  "api" = {
    name                = "lb-kopi-api"
    resource_group_name = "rg-kopi-api"
    location            = "koreacentral"
    frontend_name       = "fe-api"
    subnet              = "api"
    private_ip_address  = "10.40.2.10" # dirujuk konfigurasi nginx (proxy_pass)
    frontend_zones      = ["1", "2", "3"]
    backend_pool_name   = "be-api"
    probe               = { name = "probe-health", protocol = "Http", port = 8080, request_path = "/health" }
    rules = {
      "rule-api-8080" = { frontend_port = 8080, backend_port = 8080 }
    }
  }
}

storage_accounts = {
  # R10: foto menu, hanya lewat private endpoint (endpoint publik mati total).
  "data" = {
    name                          = "stkopidata"
    resource_group_name           = "rg-kopi-data"
    location                      = "koreacentral"
    public_network_access_enabled = false
    containers                    = ["menu"]
  }
  # R11: log nginx, endpoint publik hidup tapi firewall hanya mengizinkan subnet web (service endpoint).
  "log" = {
    name                          = "stkopilog"
    resource_group_name           = "rg-kopi-web"
    location                      = "eastasia"
    public_network_access_enabled = true
    allowed_subnets               = ["web"]
    containers                    = ["nginx-logs"]
  }
}

private_endpoints = {
  "pe-stkopidata" = {
    resource_group_name             = "rg-kopi-data"
    location                        = "koreacentral"
    subnet                          = "api"
    storage_account                 = "data"
    subresource                     = "blob"
    private_service_connection_name = "pe-stkopidata_36b573f9-4240-4ed2-a238-2f0bca5da13a"
    dns_zone_group_name             = "dnszg-kopi-stkopidata"
    private_dns_zone                = "blob"
  }
}

role_assignments = {
  "api01-read-menu"  = { virtual_machine = "vm-api01", storage_account = "data", role = "Storage Blob Data Reader" }
  "web01-write-logs" = { virtual_machine = "vm-web01", storage_account = "log", role = "Storage Blob Data Contributor" }
  "web02-write-logs" = { virtual_machine = "vm-web02", storage_account = "log", role = "Storage Blob Data Contributor" }
}
