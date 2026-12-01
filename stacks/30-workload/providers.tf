# subscription_id dibaca dari environment variable ARM_SUBSCRIPTION_ID (tidak di-hardcode).
provider "azurerm" {
  features {}

  # Storage account di proyek ini mematikan access key, jadi provider harus memakai Entra ID.
  storage_use_azuread = true

  # Resource provider sudah terdaftar di subscription; jangan coba mendaftarkan otomatis.
  resource_provider_registrations = "none"
}
