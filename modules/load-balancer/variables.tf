variable "name" {
  description = "Nama load balancer."
  type        = string
}

variable "resource_group_name" {
  description = "Resource group load balancer."
  type        = string
}

variable "location" {
  description = "Region Azure load balancer."
  type        = string
}

variable "frontend" {
  description = <<-EOT
    Frontend IP. Public LB: isi public_ip_address_id. Internal LB: isi subnet_id
    (dan private_ip_address untuk IP statis).
  EOT
  type = object({
    name                 = string
    public_ip_address_id = optional(string)
    subnet_id            = optional(string)
    private_ip_address   = optional(string)
    zones                = optional(list(string))
  })

  validation {
    condition     = (var.frontend.public_ip_address_id == null) != (var.frontend.subnet_id == null)
    error_message = "Isi tepat satu dari frontend.public_ip_address_id (public LB) atau frontend.subnet_id (internal LB)."
  }
}

variable "backend_pool_name" {
  description = "Nama backend address pool."
  type        = string
}

variable "probe" {
  description = "Health probe."
  type = object({
    name                = string
    protocol            = string
    port                = number
    request_path        = optional(string)
    interval_in_seconds = optional(number, 5)
    probe_threshold     = optional(number, 1)
    number_of_probes    = optional(number, 1)
  })

  validation {
    condition     = contains(["Tcp", "Http", "Https"], var.probe.protocol)
    error_message = "probe.protocol harus Tcp, Http, atau Https."
  }
}

variable "rules" {
  description = "Load balancing rule, key = nama rule. Semua rule memakai frontend, pool, dan probe di atas."
  type = map(object({
    protocol                = optional(string, "Tcp")
    frontend_port           = number
    backend_port            = number
    disable_outbound_snat   = optional(bool, true)
    idle_timeout_in_minutes = optional(number, 4)
    floating_ip_enabled     = optional(bool, false)
    tcp_reset_enabled       = optional(bool, false)
  }))
}

variable "tags" {
  description = "Tag load balancer."
  type        = map(string)
  default     = {}
}
