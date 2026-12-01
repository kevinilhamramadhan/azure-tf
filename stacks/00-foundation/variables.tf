variable "tags" {
  description = "Tag wajib di semua resource (R15): project, owner, env. Diisi dari stacks/common.tfvars."
  type        = map(string)

  validation {
    condition     = alltrue([for k in ["project", "owner", "env"] : contains(keys(var.tags), k)])
    error_message = "tags wajib berisi project, owner, dan env."
  }
}

variable "resource_groups" {
  description = "Resource group per fungsi, key = nama RG, value = region metadata RG."
  type        = map(string)
}

variable "required_resource_group_tag" {
  description = "Nama tag yang wajib ada di setiap resource group (Azure Policy, mode Deny)."
  type        = string
  default     = "project"
}
