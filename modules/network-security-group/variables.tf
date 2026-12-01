variable "name" {
  description = "Nama network security group."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group tempat NSG dibuat."
  type        = string
}

variable "location" {
  description = "Region Azure NSG."
  type        = string
}

variable "rules" {
  description = <<-EOT
    Aturan NSG, key = nama rule. Isi salah satu dari *_address_prefix atau *_application_security_group_ids
    untuk sumber/tujuan, dan salah satu dari destination_port_range atau destination_port_ranges.
  EOT
  type = map(object({
    priority                                   = number
    direction                                  = string
    access                                     = string
    protocol                                   = string
    description                                = optional(string)
    source_port_range                          = optional(string, "*")
    destination_port_range                     = optional(string)
    destination_port_ranges                    = optional(list(string))
    source_address_prefix                      = optional(string)
    destination_address_prefix                 = optional(string)
    source_application_security_group_ids      = optional(list(string))
    destination_application_security_group_ids = optional(list(string))
  }))
  default = {}

  validation {
    condition     = alltrue([for r in values(var.rules) : r.priority >= 100 && r.priority <= 4096])
    error_message = "Priority NSG harus di antara 100 dan 4096."
  }

  validation {
    condition     = alltrue([for r in values(var.rules) : contains(["Inbound", "Outbound"], r.direction)])
    error_message = "direction harus Inbound atau Outbound."
  }

  validation {
    condition     = alltrue([for r in values(var.rules) : contains(["Allow", "Deny"], r.access)])
    error_message = "access harus Allow atau Deny."
  }

  validation {
    condition     = alltrue([for r in values(var.rules) : (r.destination_port_range == null) != (r.destination_port_ranges == null)])
    error_message = "Isi tepat satu dari destination_port_range atau destination_port_ranges."
  }
}

variable "tags" {
  description = "Tag yang dipasang ke NSG."
  type        = map(string)
  default     = {}
}
