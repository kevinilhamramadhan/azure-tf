locals {
  ip_configuration_name = "ipconfig1"
}

resource "azurerm_network_interface" "this" {
  name                           = coalesce(var.nic_name, "${var.name}-nic")
  location                       = var.location
  resource_group_name            = var.resource_group_name
  ip_forwarding_enabled          = var.ip_forwarding_enabled
  accelerated_networking_enabled = var.accelerated_networking_enabled
  tags                           = var.tags

  ip_configuration {
    name                          = local.ip_configuration_name
    subnet_id                     = var.subnet_id
    private_ip_address_allocation = var.private_ip_address == null ? "Dynamic" : "Static"
    private_ip_address            = var.private_ip_address
  }
}

resource "azurerm_linux_virtual_machine" "this" {
  #checkov:skip=CKV_AZURE_50:VM agent extension dibutuhkan untuk manajemen tanpa Bastion (Run Command) dan agen monitoring.
  name                            = var.name
  location                        = var.location
  resource_group_name             = var.resource_group_name
  zone                            = var.zone
  size                            = var.size
  admin_username                  = var.admin_username
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.this.id]
  secure_boot_enabled             = true
  vtpm_enabled                    = true
  tags                            = var.tags

  admin_ssh_key {
    username   = var.admin_username
    public_key = var.admin_ssh_public_key
  }

  os_disk {
    caching              = "ReadWrite"
    storage_account_type = var.os_disk_storage_account_type
    disk_size_gb         = var.os_disk_size_gb
  }

  source_image_reference {
    publisher = var.source_image_reference.publisher
    offer     = var.source_image_reference.offer
    sku       = var.source_image_reference.sku
    version   = var.source_image_reference.version
  }

  # Ditulis eksplisit dengan nilai default Azure supaya plan tidak menampilkan perubahan kosong.
  additional_capabilities {
    ultra_ssd_enabled   = false
    hibernation_enabled = false
  }

  # Boot diagnostics dengan managed storage account (tanpa storage account sendiri).
  boot_diagnostics {}

  dynamic "identity" {
    for_each = var.system_assigned_identity_enabled ? [1] : []
    content {
      type = "SystemAssigned"
    }
  }

  lifecycle {
    # Image "latest" hanya dibaca saat VM dibuat; versi baru di marketplace tidak boleh memicu
    # pembuatan ulang VM. Patch OS dilakukan di dalam VM (apt), bukan dengan mengganti image.
    ignore_changes = [source_image_reference[0].version]
  }
}

resource "azurerm_network_interface_application_security_group_association" "this" {
  for_each = var.application_security_group_ids

  network_interface_id          = azurerm_network_interface.this.id
  application_security_group_id = each.value
}

resource "azurerm_network_interface_backend_address_pool_association" "this" {
  for_each = var.load_balancer_backend_pool_ids

  network_interface_id    = azurerm_network_interface.this.id
  ip_configuration_name   = local.ip_configuration_name
  backend_address_pool_id = each.value
}
