output "id" {
  description = "ID network security group."
  value       = azurerm_network_security_group.this.id
}

output "name" {
  description = "Nama network security group."
  value       = azurerm_network_security_group.this.name
}
