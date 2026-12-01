variable "name" {
  description = "Nama storage account (3-24 huruf kecil/angka, unik global)."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "Nama storage account harus 3-24 karakter huruf kecil atau angka."
  }
}

variable "resource_group_name" {
  description = "Resource group storage account."
  type        = string
}

variable "location" {
  description = "Region Azure storage account."
  type        = string
}

variable "replication_type" {
  description = "Tipe replikasi (LRS, ZRS, GRS, ...)."
  type        = string
  default     = "LRS"
}

variable "public_network_access_enabled" {
  description = "false = endpoint publik dimatikan total (akses hanya lewat private endpoint)."
  type        = bool
  default     = false
}

variable "allowed_subnet_ids" {
  description = "Subnet yang diizinkan firewall storage (butuh service endpoint Microsoft.Storage di subnet)."
  type        = list(string)
  default     = []
}

variable "blob_soft_delete_retention_days" {
  description = "Retensi soft delete blob dan container (hari)."
  type        = number
  default     = 7
}

variable "containers" {
  description = "Nama container blob yang dibuat (semuanya private)."
  type        = set(string)
  default     = []
}

variable "tags" {
  description = "Tag storage account."
  type        = map(string)
  default     = {}
}
