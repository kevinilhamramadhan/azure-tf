output "parent_zone_name_servers" {
  description = "Name server zone induk. Ini yang diisi di registrar (Exabytes) sebagai custom nameserver."
  value       = azurerm_dns_zone.parent.name_servers
}

output "app_zone_name" {
  description = "Nama zone aplikasi (dipakai stack workload untuk record alias apex)."
  value       = azurerm_dns_zone.app.name
}

output "private_zone_name" {
  description = "Nama private DNS zone internal."
  value       = azurerm_private_dns_zone.internal.name
}
