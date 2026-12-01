variable "tags" {
  description = "Tag wajib di semua resource (R15): project, owner, env. Diisi dari stacks/common.tfvars."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["project", "owner", "env"] : contains(keys(var.tags), k)])
    error_message = "tags wajib berisi project, owner, dan env."
  }
}

# ---------------------------------------------------------------------------
# Referensi ke resource milik stack lain (dibaca lewat data source, berdasarkan nama)
# ---------------------------------------------------------------------------
variable "subnets" {
  description = "Subnet dari stack 20-network yang dipakai di sini, key pendek => lokasi subnet."
  type = map(object({
    name                 = string
    virtual_network_name = string
    resource_group_name  = string
  }))
}

variable "application_security_groups" {
  description = "ASG dari stack 20-network, key pendek => lokasi ASG."
  type = map(object({
    name                = string
    resource_group_name = string
  }))
}

variable "private_dns_zones" {
  description = "Private DNS zone dari stack 20-network untuk DNS zone group private endpoint."
  type = map(object({
    name                = string
    resource_group_name = string
  }))
}

variable "public_dns_zone" {
  description = "Zone publik aplikasi dari stack 10-dns, tempat record apex alias ke IP public LB."
  type = object({
    name                = string
    resource_group_name = string
    apex_ttl            = optional(number, 300)
    apex_lb             = string
  })
}

# ---------------------------------------------------------------------------
# Compute
# ---------------------------------------------------------------------------
variable "ssh_public_key" {
  description = "Resource SSH public key Azure yang dipakai semua VM (public key bukan rahasia)."
  type = object({
    name                = string
    resource_group_name = string
    location            = string
    public_key          = string
  })
}

variable "virtual_machines" {
  description = "VM Linux, key = nama VM. subnet/asgs/load_balancer berisi key dari variable lain."
  type = map(object({
    resource_group_name              = string
    location                         = string
    zone                             = optional(string)
    size                             = optional(string, "Standard_B2ats_v2")
    subnet                           = string
    nic_name                         = string
    private_ip_address               = optional(string)
    ip_forwarding_enabled            = optional(bool, false)
    os_disk_storage_account_type     = optional(string, "StandardSSD_LRS")
    system_assigned_identity_enabled = optional(bool, false)
    asgs                             = optional(list(string), [])
    load_balancer                    = optional(string)
  }))
}

# ---------------------------------------------------------------------------
# Load balancer (R7 public, R8 internal)
# ---------------------------------------------------------------------------
variable "load_balancers" {
  description = "Load balancer Standard. Isi public_ip untuk public LB, atau subnet untuk internal LB."
  type = map(object({
    name                = string
    resource_group_name = string
    location            = string
    frontend_name       = string
    public_ip = optional(object({
      name  = string
      zones = optional(list(string), ["1", "2", "3"])
    }))
    subnet             = optional(string)
    private_ip_address = optional(string)
    frontend_zones     = optional(list(string))
    backend_pool_name  = string
    probe = object({
      name         = string
      protocol     = string
      port         = number
      request_path = optional(string)
    })
    rules = map(object({
      frontend_port = number
      backend_port  = number
    }))
  }))
}

# ---------------------------------------------------------------------------
# Storage (R10 private endpoint, R11 service endpoint)
# ---------------------------------------------------------------------------
variable "storage_accounts" {
  description = "Storage account, key pendek => konfigurasi. allowed_subnets berisi key dari var.subnets."
  type = map(object({
    name                          = string
    resource_group_name           = string
    location                      = string
    public_network_access_enabled = bool
    allowed_subnets               = optional(list(string), [])
    containers                    = set(string)
  }))
}

variable "private_endpoints" {
  description = "Private endpoint ke storage account, key = nama private endpoint."
  type = map(object({
    resource_group_name             = string
    location                        = string
    subnet                          = string
    storage_account                 = string
    subresource                     = string
    private_service_connection_name = optional(string)
    dns_zone_group_name             = string
    private_dns_zone                = string
  }))
}

variable "role_assignments" {
  description = "RBAC managed identity VM ke storage account (least privilege), key bebas yang deskriptif."
  type = map(object({
    virtual_machine = string
    storage_account = string
    role            = string
  }))
}
