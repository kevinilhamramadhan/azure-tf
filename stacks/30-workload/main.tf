# ---------------------------------------------------------------------------
# Lookup resource milik stack lain. Data source (bukan terraform_remote_state) supaya stack ini
# tidak perlu akses baca ke file state stack lain, cukup ke resource Azure-nya.
# ---------------------------------------------------------------------------
data "azurerm_subnet" "this" {
  for_each = var.subnets

  name                 = each.value.name
  virtual_network_name = each.value.virtual_network_name
  resource_group_name  = each.value.resource_group_name
}

data "azurerm_application_security_group" "this" {
  for_each = var.application_security_groups

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
}

data "azurerm_private_dns_zone" "this" {
  for_each = var.private_dns_zones

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
}

# ---------------------------------------------------------------------------
# Compute
# ---------------------------------------------------------------------------
resource "azurerm_ssh_public_key" "this" {
  name                = var.ssh_public_key.name
  resource_group_name = var.ssh_public_key.resource_group_name
  location            = var.ssh_public_key.location
  public_key          = var.ssh_public_key.public_key
  tags                = var.tags
}

module "vm" {
  source   = "../../modules/linux-virtual-machine"
  for_each = var.virtual_machines

  name                             = each.key
  resource_group_name              = each.value.resource_group_name
  location                         = each.value.location
  zone                             = each.value.zone
  size                             = each.value.size
  subnet_id                        = data.azurerm_subnet.this[each.value.subnet].id
  nic_name                         = each.value.nic_name
  private_ip_address               = each.value.private_ip_address
  ip_forwarding_enabled            = each.value.ip_forwarding_enabled
  os_disk_storage_account_type     = each.value.os_disk_storage_account_type
  system_assigned_identity_enabled = each.value.system_assigned_identity_enabled
  admin_ssh_public_key             = azurerm_ssh_public_key.this.public_key
  tags                             = var.tags

  application_security_group_ids = {
    for a in each.value.asgs : a => data.azurerm_application_security_group.this[a].id
  }

  load_balancer_backend_pool_ids = each.value.load_balancer == null ? {} : {
    (each.value.load_balancer) = module.lb[each.value.load_balancer].backend_address_pool_id
  }
}

# ---------------------------------------------------------------------------
# Load balancer
# ---------------------------------------------------------------------------
resource "azurerm_public_ip" "lb" {
  for_each = { for k, lb in var.load_balancers : k => lb if lb.public_ip != null }

  name                = each.value.public_ip.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  allocation_method   = "Static"
  sku                 = "Standard"
  zones               = each.value.public_ip.zones
  tags                = var.tags

  lifecycle {
    # IP publik ini dirujuk DNS (alias) dan klien; jangan sampai terlepas karena perubahan tak sengaja.
    prevent_destroy = true
  }
}

module "lb" {
  source   = "../../modules/load-balancer"
  for_each = var.load_balancers

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  backend_pool_name   = each.value.backend_pool_name
  probe               = each.value.probe
  rules               = each.value.rules
  tags                = var.tags

  frontend = {
    name                 = each.value.frontend_name
    public_ip_address_id = each.value.public_ip == null ? null : azurerm_public_ip.lb[each.key].id
    subnet_id            = each.value.subnet == null ? null : data.azurerm_subnet.this[each.value.subnet].id
    private_ip_address   = each.value.private_ip_address
    zones                = each.value.frontend_zones
  }
}

# Record apex (kopi.vine.my.id) sebagai ALIAS ke resource public IP, bukan IP literal: kalau IP berubah,
# record ikut berubah otomatis, dan kalau public IP dihapus record jadi kosong (tidak menunjuk IP orang lain).
resource "azurerm_dns_a_record" "apex" {
  name                = "@"
  zone_name           = var.public_dns_zone.name
  resource_group_name = var.public_dns_zone.resource_group_name
  ttl                 = var.public_dns_zone.apex_ttl
  target_resource_id  = azurerm_public_ip.lb[var.public_dns_zone.apex_lb].id
  tags                = var.tags
}

# ---------------------------------------------------------------------------
# Storage
# ---------------------------------------------------------------------------
module "storage" {
  source   = "../../modules/storage-account"
  for_each = var.storage_accounts

  name                          = each.value.name
  resource_group_name           = each.value.resource_group_name
  location                      = each.value.location
  public_network_access_enabled = each.value.public_network_access_enabled
  allowed_subnet_ids            = [for s in each.value.allowed_subnets : data.azurerm_subnet.this[s].id]
  containers                    = each.value.containers
  tags                          = var.tags
}

resource "azurerm_private_endpoint" "this" {
  for_each = var.private_endpoints

  name                = each.key
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  subnet_id           = data.azurerm_subnet.this[each.value.subnet].id
  tags                = var.tags

  private_service_connection {
    name                           = coalesce(each.value.private_service_connection_name, each.key)
    private_connection_resource_id = module.storage[each.value.storage_account].id
    subresource_names              = [each.value.subresource]
    is_manual_connection           = false
  }

  # Zone group: Azure membuat/menghapus record A <akun>.privatelink.blob.core.windows.net otomatis.
  private_dns_zone_group {
    name                 = each.value.dns_zone_group_name
    private_dns_zone_ids = [data.azurerm_private_dns_zone.this[each.value.private_dns_zone].id]
  }

  lifecycle {
    # Azure menyimpan ID target dengan "resourcegroups" huruf kecil (PE dibuat lewat portal), sedangkan
    # provider membandingkan string secara case-sensitive sehingga plan selalu ingin MEMBUAT ULANG PE.
    # Target PE tidak pernah berubah tanpa mengganti storage account (yang sudah memaksa replace sendiri).
    ignore_changes = [private_service_connection[0].private_connection_resource_id]
  }
}

# ---------------------------------------------------------------------------
# RBAC: managed identity VM ke data plane storage (pengganti access key)
# ---------------------------------------------------------------------------
resource "azurerm_role_assignment" "this" {
  for_each = var.role_assignments

  scope                = module.storage[each.value.storage_account].id
  role_definition_name = each.value.role
  principal_id         = module.vm[each.value.virtual_machine].principal_id
  # Wajib untuk identity yang baru dibuat: melewati pengecekan replikasi Entra ID yang kadang
  # belum melihat principal baru dan membuat apply gagal.
  principal_type = "ServicePrincipal"
}
