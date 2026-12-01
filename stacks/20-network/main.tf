locals {
  # Daftar "vnet/subnet" untuk setiap asosiasi, dibangun dari input statis (tfvars),
  # sehingga key for_each selalu diketahui saat plan.
  nsg_by_subnet = merge([
    for nk, n in var.network_security_groups : {
      for s in n.subnets : "${s.vnet}/${s.subnet}" => nk
    }
  ]...)

  rt_by_subnet = merge([
    for rk, r in var.route_tables : {
      for s in r.subnets : "${s.vnet}/${s.subnet}" => rk
    }
  ]...)

  nat_by_subnet = merge([
    for gk, g in var.nat_gateways : {
      for s in g.subnets : "${s.vnet}/${s.subnet}" => gk
    } if g.enabled
  ]...)

  spokes = { for k, v in var.vnets : k => v if k != var.hub_vnet_key }

  routes = merge([
    for rk, r in var.route_tables : {
      for name, route in r.routes : "${rk}/${name}" => merge(route, { table = rk, name = name })
    }
  ]...)
}

# ---------------------------------------------------------------------------
# Application security group (R6)
# ---------------------------------------------------------------------------
resource "azurerm_application_security_group" "this" {
  for_each = var.application_security_groups

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  tags                = var.tags
}

# ---------------------------------------------------------------------------
# NSG (R6). Aturan memakai ASG, bukan IP, sehingga VM baru cukup dimasukkan ke ASG.
# ---------------------------------------------------------------------------
module "nsg" {
  source   = "../../modules/network-security-group"
  for_each = var.network_security_groups

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  tags                = var.tags

  rules = {
    for rn, r in each.value.rules : rn => {
      priority                                   = r.priority
      direction                                  = r.direction
      access                                     = r.access
      protocol                                   = r.protocol
      description                                = r.description
      source_port_range                          = r.source_port_range
      destination_port_range                     = r.destination_port_range
      destination_port_ranges                    = r.destination_port_ranges
      source_address_prefix                      = r.source_address_prefix
      destination_address_prefix                 = r.destination_address_prefix
      source_application_security_group_ids      = r.source_asgs == null ? null : [for a in r.source_asgs : azurerm_application_security_group.this[a].id]
      destination_application_security_group_ids = r.destination_asgs == null ? null : [for a in r.destination_asgs : azurerm_application_security_group.this[a].id]
    }
  }
}

# ---------------------------------------------------------------------------
# Route table (R4): spoke web <-> spoke api lewat NVA.
# ---------------------------------------------------------------------------
resource "azurerm_route_table" "this" {
  for_each = var.route_tables

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  # Route BGP tidak dipakai (tanpa VPN/ExpressRoute); tetap diizinkan sesuai default Azure.
  bgp_route_propagation_enabled = true
  tags                          = var.tags
}

resource "azurerm_route" "this" {
  for_each = local.routes

  name                   = each.value.name
  resource_group_name    = var.route_tables[each.value.table].resource_group_name
  route_table_name       = azurerm_route_table.this[each.value.table].name
  address_prefix         = each.value.address_prefix
  next_hop_type          = each.value.next_hop_type
  next_hop_in_ip_address = each.value.next_hop_in_ip_address
}

# ---------------------------------------------------------------------------
# Service endpoint policy (R11)
# ---------------------------------------------------------------------------
# ID storage account dibangun dari nama, bukan data source: storage account dibuat di stack
# 30-workload (yang berjalan SETELAH stack ini), jadi lookup akan gagal saat deploy dari nol.
locals {
  subscription_id = data.azurerm_client_config.current.subscription_id
}

data "azurerm_client_config" "current" {}

resource "azurerm_subnet_service_endpoint_storage_policy" "this" {
  for_each = var.service_endpoint_policies

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  tags                = var.tags

  definition {
    name    = each.value.definition_name
    service = "Microsoft.Storage"
    # Hanya storage account ini yang bisa dijangkau lewat service endpoint dari subnet terkait.
    service_resources = [for sa in each.value.storage_accounts : "/subscriptions/${local.subscription_id}/resourceGroups/${sa.resource_group_name}/providers/Microsoft.Storage/storageAccounts/${sa.name}"]
  }
}

# ---------------------------------------------------------------------------
# VNet + subnet (R1)
# ---------------------------------------------------------------------------
module "vnet" {
  source   = "../../modules/virtual-network"
  for_each = var.vnets

  name                = each.value.name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  address_space       = each.value.address_space
  tags                = var.tags

  subnets = {
    for sn, s in each.value.subnets : sn => {
      address_prefixes                  = s.address_prefixes
      default_outbound_access_enabled   = s.default_outbound_access_enabled
      private_endpoint_network_policies = s.private_endpoint_network_policies
      service_endpoints                 = s.service_endpoints
      service_endpoint_policy_ids = length(s.service_endpoint_policy_keys) == 0 ? null : [
        for pk in s.service_endpoint_policy_keys : azurerm_subnet_service_endpoint_storage_policy.this[pk].id
      ]
    }
  }

  subnet_network_security_group_ids = {
    for key, nk in local.nsg_by_subnet : split("/", key)[1] => module.nsg[nk].id
    if split("/", key)[0] == each.key
  }

  subnet_route_table_ids = {
    for key, rk in local.rt_by_subnet : split("/", key)[1] => azurerm_route_table.this[rk].id
    if split("/", key)[0] == each.key
  }
}

# ---------------------------------------------------------------------------
# Peering hub <-> spoke (R1). Spoke tidak saling peering: trafik spoke-ke-spoke lewat NVA hub.
# ---------------------------------------------------------------------------
resource "azurerm_virtual_network_peering" "hub_to_spoke" {
  for_each = local.spokes

  name                      = "peer-hub-to-${each.key}"
  resource_group_name       = var.vnets[var.hub_vnet_key].resource_group_name
  virtual_network_name      = module.vnet[var.hub_vnet_key].name
  remote_virtual_network_id = module.vnet[each.key].id
  # Paket yang masuk ke hub dari spoke selalu berasal dari spoke itu sendiri, jadi tidak perlu.
  allow_forwarded_traffic = false
}

resource "azurerm_virtual_network_peering" "spoke_to_hub" {
  for_each = local.spokes

  name                      = "peer-${each.key}-to-hub"
  resource_group_name       = each.value.resource_group_name
  virtual_network_name      = module.vnet[each.key].name
  remote_virtual_network_id = module.vnet[var.hub_vnet_key].id
  # Wajib true: paket dari spoke lain yang diteruskan NVA masuk ke spoke ini lewat peering hub.
  allow_forwarded_traffic = true
}

# ---------------------------------------------------------------------------
# Private DNS (R10, R12)
# ---------------------------------------------------------------------------
resource "azurerm_private_dns_zone" "privatelink_blob" {
  name                = var.private_link_dns.zone_name
  resource_group_name = var.private_link_dns.resource_group_name
  tags                = var.tags
}

resource "azurerm_private_dns_zone_virtual_network_link" "privatelink_blob" {
  for_each = var.private_link_dns.links

  name                = each.value.name
  private_dns_zone_id = azurerm_private_dns_zone.privatelink_blob.id
  virtual_network_id  = module.vnet[each.value.vnet].id
  # Record privatelink dikelola zone group private endpoint, bukan auto-registration VM.
  registration_enabled = false
  tags                 = var.tags
}

# Zone dimiliki stack 10-dns; di sini hanya dibaca (data source), lalu di-link ke VNet.
data "azurerm_private_dns_zone" "internal" {
  name                = var.internal_dns_zone.name
  resource_group_name = var.internal_dns_zone.resource_group_name
}

resource "azurerm_private_dns_zone_virtual_network_link" "internal" {
  for_each = var.vnets

  name                = each.value.private_dns_link_name
  private_dns_zone_id = data.azurerm_private_dns_zone.internal.id
  virtual_network_id  = module.vnet[each.key].id
  # Auto-registration: VM di VNet ini otomatis mendapat record A <nama-vm>.kopi.internal.
  registration_enabled = true
  tags                 = var.tags
}

# ---------------------------------------------------------------------------
# NAT Gateway (R9)
# ---------------------------------------------------------------------------
resource "azurerm_public_ip" "nat" {
  for_each = { for k, g in var.nat_gateways : k => g if g.enabled }

  name                = each.value.public_ip_name
  resource_group_name = each.value.resource_group_name
  location            = each.value.location
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_nat_gateway" "this" {
  for_each = { for k, g in var.nat_gateways : k => g if g.enabled }

  name                    = each.value.name
  resource_group_name     = each.value.resource_group_name
  location                = each.value.location
  sku_name                = "Standard"
  idle_timeout_in_minutes = 4
  tags                    = var.tags
}

resource "azurerm_nat_gateway_public_ip_association" "this" {
  for_each = azurerm_nat_gateway.this

  nat_gateway_id       = each.value.id
  public_ip_address_id = azurerm_public_ip.nat[each.key].id
}

resource "azurerm_subnet_nat_gateway_association" "this" {
  for_each = local.nat_by_subnet

  subnet_id      = module.vnet[split("/", each.key)[0]].subnet_ids[split("/", each.key)[1]]
  nat_gateway_id = azurerm_nat_gateway.this[each.value].id
}

# ---------------------------------------------------------------------------
# Bastion (R5)
# ---------------------------------------------------------------------------
resource "azurerm_public_ip" "bastion" {
  count = var.bastion.enabled ? 1 : 0

  name                = var.bastion.public_ip_name
  resource_group_name = var.bastion.resource_group_name
  location            = var.bastion.location
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_bastion_host" "this" {
  count = var.bastion.enabled ? 1 : 0

  name                = var.bastion.name
  resource_group_name = var.bastion.resource_group_name
  location            = var.bastion.location
  sku                 = "Basic"
  tags                = var.tags

  ip_configuration {
    name                 = "ipconfig1"
    subnet_id            = module.vnet[var.hub_vnet_key].subnet_ids["AzureBastionSubnet"]
    public_ip_address_id = azurerm_public_ip.bastion[0].id
  }
}
