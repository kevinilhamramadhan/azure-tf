data "azurerm_subscription" "current" {}

# Built-in policy, dirujuk dengan GUID (name) karena GUID tidak pernah berubah, display name bisa.
data "azurerm_policy_definition" "require_rg_tag" {
  name = "96670d01-0a4d-4649-9c89-2d3abc0a5025" # Require a tag on resource groups
}

data "azurerm_policy_definition" "nic_no_public_ip" {
  name = "83a86a26-fd1f-447c-b59d-e51f44264114" # Network interfaces should not have public IPs
}

# Nama assignment (GUID acak dari portal) dipertahankan agar resource yang sudah ada bisa di-import
# tanpa dibuat ulang.
resource "azurerm_subscription_policy_assignment" "require_rg_tag" {
  name                 = "94332485d895561d82e001fa"
  display_name         = "Require a tag on resource groups"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition.require_rg_tag.id

  parameters = jsonencode({
    tagName = { value = var.required_resource_group_tag }
  })
}

# R3: tidak ada VM dengan public IP. Public IP hanya untuk resource jaringan (LB, NAT, Bastion).
resource "azurerm_subscription_policy_assignment" "nic_no_public_ip" {
  name                 = "91479eee66ca52d080df32c3"
  display_name         = "Network interfaces should not have public IPs"
  subscription_id      = data.azurerm_subscription.current.id
  policy_definition_id = data.azurerm_policy_definition.nic_no_public_ip.id
  parameters           = jsonencode({})
}
