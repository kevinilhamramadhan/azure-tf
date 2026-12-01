output "id" {
  description = "ID load balancer."
  value       = azurerm_lb.this.id
}

output "backend_address_pool_id" {
  description = "ID backend address pool."
  value       = azurerm_lb_backend_address_pool.this.id
}

output "frontend_private_ip_address" {
  description = "IP privat frontend (internal LB). Kosong untuk public LB."
  value       = azurerm_lb.this.frontend_ip_configuration[0].private_ip_address
}
