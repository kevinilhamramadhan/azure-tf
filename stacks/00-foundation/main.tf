resource "azurerm_resource_group" "this" {
  for_each = var.resource_groups

  name     = each.key
  location = each.value
  tags     = var.tags

  lifecycle {
    # RG berisi seluruh workload; jangan sampai terhapus oleh perubahan kode yang tidak disengaja.
    prevent_destroy = true
  }
}
