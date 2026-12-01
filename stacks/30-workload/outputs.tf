output "public_lb_ip" {
  description = "IP publik load balancer web. Aplikasi: http://<ip>/ atau http://kopi.vine.my.id/"
  value       = { for k, p in azurerm_public_ip.lb : k => p.ip_address }
}

output "vm_private_ips" {
  description = "IP privat setiap VM."
  value       = { for k, v in module.vm : k => v.private_ip_address }
}

output "internal_lb_ip" {
  description = "IP frontend internal load balancer (target proxy nginx /api/)."
  value       = { for k, l in module.lb : k => l.frontend_private_ip_address if var.load_balancers[k].subnet != null }
}

output "vm_principal_ids" {
  description = "Object ID managed identity VM (yang punya)."
  value       = { for k, v in module.vm : k => v.principal_id if v.principal_id != null }
}
