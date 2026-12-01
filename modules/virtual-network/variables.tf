variable "name" {
  description = "Nama virtual network."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group tempat VNet dibuat."
  type        = string
}

variable "location" {
  description = "Region Azure VNet."
  type        = string
}

variable "address_space" {
  description = "Daftar CIDR address space VNet."
  type        = list(string)

  validation {
    condition     = alltrue([for c in var.address_space : can(cidrhost(c, 0))])
    error_message = "Setiap address_space harus CIDR yang valid."
  }
}

variable "subnets" {
  description = "Subnet di VNet, key = nama subnet."
  type = map(object({
    address_prefixes                  = list(string)
    default_outbound_access_enabled   = optional(bool, false)
    private_endpoint_network_policies = optional(string, "Disabled")
    service_endpoints                 = optional(list(string), [])
    service_endpoint_policy_ids       = optional(list(string))
  }))

  validation {
    condition     = alltrue(flatten([for s in values(var.subnets) : [for p in s.address_prefixes : can(cidrhost(p, 0))]]))
    error_message = "Setiap address_prefixes subnet harus CIDR yang valid."
  }
}

# Asosiasi NSG/route table dipisah dari var.subnets dengan key statis (nama subnet).
# Alasannya: for_each tidak boleh bergantung pada nilai yang baru diketahui saat apply
# (ID NSG/route table baru), jadi kondisi "subnet ini punya NSG?" tidak bisa dibaca dari ID.
variable "subnet_network_security_group_ids" {
  description = "Map nama subnet => ID NSG yang dipasang ke subnet itu."
  type        = map(string)
  default     = {}
}

variable "subnet_route_table_ids" {
  description = "Map nama subnet => ID route table yang dipasang ke subnet itu."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tag yang dipasang ke VNet."
  type        = map(string)
  default     = {}
}
