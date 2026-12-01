variable "name" {
  description = "Nama VM (juga dipakai sebagai hostname)."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group VM dan NIC."
  type        = string
}

variable "location" {
  description = "Region Azure VM."
  type        = string
}

variable "zone" {
  description = "Availability zone VM. null = tanpa zone (regional)."
  type        = string
  default     = null
}

variable "size" {
  description = "Ukuran VM."
  type        = string
  default     = "Standard_B2ats_v2"
}

variable "subnet_id" {
  description = "ID subnet untuk NIC."
  type        = string
}

variable "nic_name" {
  description = "Nama NIC. Default <name>-nic. Diisi eksplisit untuk NIC yang sudah ada (nama buatan portal)."
  type        = string
  default     = null
}

variable "private_ip_address" {
  description = "IP privat statis. null = alokasi dinamis."
  type        = string
  default     = null
}

variable "ip_forwarding_enabled" {
  description = "Aktifkan IP forwarding di NIC (wajib untuk NVA/router)."
  type        = bool
  default     = false
}

variable "accelerated_networking_enabled" {
  description = "Aktifkan accelerated networking di NIC."
  type        = bool
  default     = true
}

variable "admin_username" {
  description = "Username admin Linux."
  type        = string
  default     = "azureuser"
}

variable "admin_ssh_public_key" {
  description = "Public key SSH untuk admin. Login password dimatikan."
  type        = string
}

variable "os_disk_storage_account_type" {
  description = "Tipe disk OS."
  type        = string
  default     = "StandardSSD_LRS"

  validation {
    condition     = contains(["Standard_LRS", "StandardSSD_LRS", "Premium_LRS", "StandardSSD_ZRS", "Premium_ZRS"], var.os_disk_storage_account_type)
    error_message = "Tipe disk OS tidak dikenal."
  }
}

variable "os_disk_size_gb" {
  description = "Ukuran disk OS (GB)."
  type        = number
  default     = 30
}

variable "source_image_reference" {
  description = "Image marketplace VM."
  type = object({
    publisher = string
    offer     = string
    sku       = string
    version   = string
  })
  default = {
    publisher = "canonical"
    offer     = "ubuntu-24_04-lts"
    sku       = "server"
    version   = "latest"
  }
}

variable "system_assigned_identity_enabled" {
  description = "Aktifkan system-assigned managed identity."
  type        = bool
  default     = false
}

# Key statis (bukan list ID) supaya for_each tetap valid walau ID baru diketahui saat apply.
variable "application_security_group_ids" {
  description = "Map label => ID application security group yang dipasang ke NIC."
  type        = map(string)
  default     = {}
}

variable "load_balancer_backend_pool_ids" {
  description = "Map label => ID backend pool load balancer yang memuat NIC ini."
  type        = map(string)
  default     = {}
}

variable "tags" {
  description = "Tag untuk NIC dan VM."
  type        = map(string)
  default     = {}
}
