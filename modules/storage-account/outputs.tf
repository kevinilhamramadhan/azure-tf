output "id" {
  description = "ID storage account."
  value       = azurerm_storage_account.this.id
}

output "name" {
  description = "Nama storage account."
  value       = azurerm_storage_account.this.name
}

output "primary_blob_endpoint" {
  description = "Endpoint blob (https://<nama>.blob.core.windows.net/)."
  value       = azurerm_storage_account.this.primary_blob_endpoint
}
