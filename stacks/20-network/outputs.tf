output "vnet_ids" {
  description = "Map key VNet => ID."
  value       = { for k, v in module.vnet : k => v.id }
}

output "subnet_ids" {
  description = "Map key VNet => (map nama subnet => ID subnet). Dibaca stack 30-workload."
  value       = { for k, v in module.vnet : k => v.subnet_ids }
}

output "application_security_group_ids" {
  description = "Map key ASG => ID. Dibaca stack 30-workload untuk dipasang ke NIC VM."
  value       = { for k, a in azurerm_application_security_group.this : k => a.id }
}

output "privatelink_blob_zone_id" {
  description = "ID private DNS zone privatelink.blob untuk DNS zone group private endpoint."
  value       = azurerm_private_dns_zone.privatelink_blob.id
}

output "nat_gateway_public_ips" {
  description = "IP publik outbound per NAT Gateway (kosong kalau NAT dimatikan)."
  value       = { for k, p in azurerm_public_ip.nat : k => p.ip_address }
}
