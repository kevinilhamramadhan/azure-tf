variable "tags" {
  description = "Tag wajib di semua resource (R15): project, owner, env. Diisi dari stacks/common.tfvars."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["project", "owner", "env"] : contains(keys(var.tags), k)])
    error_message = "tags wajib berisi project, owner, dan env."
  }
}

variable "hub_vnet_key" {
  description = "Key VNet hub di var.vnets. VNet lain dianggap spoke dan di-peering ke hub."
  type        = string
  default     = "hub"
}

variable "vnets" {
  description = "VNet hub-spoke (R1). Key pendek (hub/web/api) dipakai sebagai referensi di variable lain."
  type = map(object({
    name                = string
    resource_group_name = string
    location            = string
    address_space       = list(string)
    subnets = map(object({
      address_prefixes                  = list(string)
      default_outbound_access_enabled   = optional(bool, false)
      private_endpoint_network_policies = optional(string, "Disabled")
      service_endpoints                 = optional(list(string), [])
      service_endpoint_policy_keys      = optional(list(string), [])
    }))
    private_dns_link_name = string
  }))
}

variable "application_security_groups" {
  description = "ASG untuk aturan NSG berbasis peran VM (R6), key pendek => lokasi ASG."
  type = map(object({
    name                = string
    resource_group_name = string
    location            = string
  }))
}

variable "network_security_groups" {
  description = <<-EOT
    NSG per subnet. Di rules, source_asgs/destination_asgs berisi key dari var.application_security_groups
    (bukan ID), supaya aturan bisa ditulis di tfvars.
  EOT
  type = map(object({
    name                = string
    resource_group_name = string
    location            = string
    subnets             = list(object({ vnet = string, subnet = string }))
    rules = map(object({
      priority                   = number
      direction                  = string
      access                     = string
      protocol                   = string
      description                = optional(string)
      source_port_range          = optional(string, "*")
      destination_port_range     = optional(string)
      destination_port_ranges    = optional(list(string))
      source_address_prefix      = optional(string)
      destination_address_prefix = optional(string)
      source_asgs                = optional(list(string))
      destination_asgs           = optional(list(string))
    }))
  }))
}

variable "route_tables" {
  description = "Route table (UDR) yang memaksa trafik antar-spoke lewat NVA di hub (R4)."
  type = map(object({
    name                = string
    resource_group_name = string
    location            = string
    subnets             = list(object({ vnet = string, subnet = string }))
    routes = map(object({
      address_prefix         = string
      next_hop_type          = optional(string, "VirtualAppliance")
      next_hop_in_ip_address = optional(string)
    }))
  }))
}

variable "service_endpoint_policies" {
  description = "Service endpoint policy: subnet hanya boleh ke storage account tertentu lewat service endpoint (R11)."
  type = map(object({
    name                = string
    resource_group_name = string
    location            = string
    definition_name     = string
    storage_accounts    = list(object({ name = string, resource_group_name = string }))
  }))
  default = {}
}

variable "private_link_dns" {
  description = "Private DNS zone privatelink untuk private endpoint blob, beserta VNet yang meresolve-nya (R10)."
  type = object({
    zone_name           = string
    resource_group_name = string
    links               = map(object({ vnet = string, name = string }))
  })
}

variable "internal_dns_zone" {
  description = "Private DNS zone internal dari stack 10-dns. Semua VNet di-link dengan auto-registration (R12)."
  type = object({
    name                = string
    resource_group_name = string
  })
}

variable "nat_gateways" {
  description = <<-EOT
    NAT Gateway per region untuk outbound internet dengan IP tetap (R9). enabled = false untuk mode hemat:
    resource dihapus, dan dibuat lagi saat butuh apt/pip.
  EOT
  type = map(object({
    enabled             = bool
    name                = string
    public_ip_name      = string
    resource_group_name = string
    location            = string
    subnets             = list(object({ vnet = string, subnet = string }))
  }))
  default = {}
}

variable "bastion" {
  description = "Azure Bastion Basic di hub (R5). enabled = false untuk mode hemat."
  type = object({
    enabled             = bool
    name                = string
    public_ip_name      = string
    resource_group_name = string
    location            = string
  })
}
