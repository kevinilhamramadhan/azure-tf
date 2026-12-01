output "id" {
  description = "ID virtual network."
  value       = azurerm_virtual_network.this.id
}

output "name" {
  description = "Nama virtual network."
  value       = azurerm_virtual_network.this.name
}

output "subnet_ids" {
  description = "Map nama subnet => ID subnet."
  value       = { for k, s in azurerm_subnet.this : k => s.id }
}
