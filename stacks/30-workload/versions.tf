terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 5.15"
    }
  }

  # State lokal (sesuai keputusan proyek). File terraform.tfstate di folder ini TIDAK di-commit
  # (lihat .gitignore). Untuk kerja tim/CI, ganti ke backend "azurerm" (lihat README).
}
