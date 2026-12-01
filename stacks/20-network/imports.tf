# Import satu kali (brownfield). Hapus file ini setelah `terraform apply` sukses.
# ID dibangun dari nilai di terraform.tfvars, jadi tidak ada ID yang ditulis dua kali.
locals {
  sub = "/subscriptions/567cb998-ac5c-4fb8-a011-0c7119628d41"

  import_subnets = merge([
    for vk, v in var.vnets : {
      for sn, s in v.subnets : "${vk}/${sn}" => {
        vnet   = vk
        subnet = sn
        id     = "${local.sub}/resourceGroups/${v.resource_group_name}/providers/Microsoft.Network/virtualNetworks/${v.name}/subnets/${sn}"
      }
    }
  ]...)

  import_nsg_rules = merge([
    for nk, n in var.network_security_groups : {
      for rn, r in n.rules : "${nk}/${rn}" => {
        nsg  = nk
        rule = rn
        id   = "${local.sub}/resourceGroups/${n.resource_group_name}/providers/Microsoft.Network/networkSecurityGroups/${n.name}/securityRules/${rn}"
      }
    }
  ]...)
}

import {
  for_each = var.vnets
  to       = module.vnet[each.key].azurerm_virtual_network.this
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Network/virtualNetworks/${each.value.name}"
}

import {
  for_each = local.import_subnets
  to       = module.vnet[each.value.vnet].azurerm_subnet.this[each.value.subnet]
  id       = each.value.id
}

import {
  for_each = { for k in keys(local.nsg_by_subnet) : k => local.import_subnets[k] }
  to       = module.vnet[each.value.vnet].azurerm_subnet_network_security_group_association.this[each.value.subnet]
  id       = each.value.id
}

import {
  for_each = { for k in keys(local.rt_by_subnet) : k => local.import_subnets[k] }
  to       = module.vnet[each.value.vnet].azurerm_subnet_route_table_association.this[each.value.subnet]
  id       = each.value.id
}

import {
  for_each = local.spokes
  to       = azurerm_virtual_network_peering.hub_to_spoke[each.key]
  id       = "${local.sub}/resourceGroups/${var.vnets["hub"].resource_group_name}/providers/Microsoft.Network/virtualNetworks/${var.vnets["hub"].name}/virtualNetworkPeerings/peer-hub-to-${each.key}"
}

import {
  for_each = local.spokes
  to       = azurerm_virtual_network_peering.spoke_to_hub[each.key]
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Network/virtualNetworks/${each.value.name}/virtualNetworkPeerings/peer-${each.key}-to-hub"
}

import {
  for_each = var.application_security_groups
  to       = azurerm_application_security_group.this[each.key]
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Network/applicationSecurityGroups/${each.value.name}"
}

import {
  for_each = var.network_security_groups
  to       = module.nsg[each.key].azurerm_network_security_group.this
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Network/networkSecurityGroups/${each.value.name}"
}

import {
  for_each = local.import_nsg_rules
  to       = module.nsg[each.value.nsg].azurerm_network_security_rule.this[each.value.rule]
  id       = each.value.id
}

import {
  for_each = var.route_tables
  to       = azurerm_route_table.this[each.key]
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Network/routeTables/${each.value.name}"
}

import {
  for_each = local.routes
  to       = azurerm_route.this[each.key]
  id       = "${local.sub}/resourceGroups/${var.route_tables[each.value.table].resource_group_name}/providers/Microsoft.Network/routeTables/${var.route_tables[each.value.table].name}/routes/${each.value.name}"
}

import {
  for_each = var.service_endpoint_policies
  to       = azurerm_subnet_service_endpoint_storage_policy.this[each.key]
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Network/serviceEndpointPolicies/${each.value.name}"
}

import {
  to = azurerm_private_dns_zone.privatelink_blob
  id = "${local.sub}/resourceGroups/${var.private_link_dns.resource_group_name}/providers/Microsoft.Network/privateDnsZones/${var.private_link_dns.zone_name}"
}

import {
  for_each = var.private_link_dns.links
  to       = azurerm_private_dns_zone_virtual_network_link.privatelink_blob[each.key]
  id       = "${local.sub}/resourceGroups/${var.private_link_dns.resource_group_name}/providers/Microsoft.Network/privateDnsZones/${var.private_link_dns.zone_name}/virtualNetworkLinks/${each.value.name}"
}

import {
  for_each = var.vnets
  to       = azurerm_private_dns_zone_virtual_network_link.internal[each.key]
  id       = "${local.sub}/resourceGroups/${var.internal_dns_zone.resource_group_name}/providers/Microsoft.Network/privateDnsZones/${var.internal_dns_zone.name}/virtualNetworkLinks/${each.value.private_dns_link_name}"
}
