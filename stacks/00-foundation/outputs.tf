output "resource_group_names" {
  description = "Nama resource group yang dikelola."
  value       = keys(azurerm_resource_group.this)
}

output "policy_assignment_ids" {
  description = "ID policy assignment di level subscription."
  value = {
    require_rg_tag   = azurerm_subscription_policy_assignment.require_rg_tag.id
    nic_no_public_ip = azurerm_subscription_policy_assignment.nic_no_public_ip.id
  }
}
