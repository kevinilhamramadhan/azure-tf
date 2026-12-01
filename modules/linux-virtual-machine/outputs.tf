output "id" {
  description = "ID VM."
  value       = azurerm_linux_virtual_machine.this.id
}

output "name" {
  description = "Nama VM."
  value       = azurerm_linux_virtual_machine.this.name
}

output "network_interface_id" {
  description = "ID NIC VM."
  value       = azurerm_network_interface.this.id
}

output "private_ip_address" {
  description = "IP privat VM."
  value       = azurerm_network_interface.this.private_ip_address
}

output "principal_id" {
  description = "Object ID system-assigned managed identity (null kalau tidak aktif)."
  value       = try(azurerm_linux_virtual_machine.this.identity[0].principal_id, null)
}
