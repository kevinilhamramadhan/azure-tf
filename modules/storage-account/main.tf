resource "azurerm_storage_account" "this" {
  #checkov:skip=CKV2_AZURE_1:Enkripsi pakai Microsoft-managed key; CMK butuh Key Vault + rotasi, di luar cakupan lab.
  #checkov:skip=CKV_AZURE_206:LRS cukup untuk lab (data bisa dibuat ulang dari repo); produksi pakai ZRS/GRS.
  #checkov:skip=CKV_AZURE_33:Queue service tidak dipakai.
  #checkov:skip=CKV2_AZURE_33:Tidak semua akun pakai private endpoint; stkopilog sengaja pakai service endpoint (R11).
  #checkov:skip=CKV_AZURE_59:Akses publik diatur per akun lewat variable; akun yang publik tetap default_action Deny + VNet rule.
  name                     = var.name
  resource_group_name      = var.resource_group_name
  location                 = var.location
  account_kind             = "StorageV2"
  account_tier             = "Standard"
  account_replication_type = var.replication_type
  access_tier              = "Hot"

  # Baseline keamanan: hanya Entra ID (managed identity + RBAC), tanpa access key/SAS berbasis key,
  # tanpa akses anonim, HTTPS + TLS 1.2.
  shared_access_key_enabled        = false
  default_to_oauth_authentication  = true
  local_user_enabled               = false
  allow_nested_items_to_be_public  = false
  cross_tenant_replication_enabled = false
  https_traffic_only_enabled       = true
  min_tls_version                  = "TLS1_2"
  public_network_access            = var.public_network_access_enabled ? "Enabled" : "Disabled"

  network_rules {
    default_action             = "Deny"
    bypass                     = ["AzureServices"]
    virtual_network_subnet_ids = var.allowed_subnet_ids
  }

  blob_properties {
    delete_retention_policy {
      days = var.blob_soft_delete_retention_days
    }
    container_delete_retention_policy {
      days = var.blob_soft_delete_retention_days
    }
  }

  tags = var.tags

  lifecycle {
    # Storage account berisi data (foto, log). Menghapusnya harus disengaja: hapus blok ini dulu.
    prevent_destroy = true
  }
}

resource "azurerm_storage_container" "this" {
  #checkov:skip=CKV2_AZURE_21:Log baca blob (diagnostic settings ke Log Analytics) belum dipasang karena biaya; lihat README.
  for_each = var.containers

  name                  = each.value
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"
}
