# Import satu kali (brownfield). Hapus file ini setelah `terraform apply` sukses.
locals {
  sub = "/subscriptions/567cb998-ac5c-4fb8-a011-0c7119628d41"

  # Nama role assignment adalah GUID acak buatan portal, jadi satu-satunya ID yang ditulis manual.
  import_role_assignment_names = {
    "api01-read-menu"  = "3977736a-6655-423b-bbec-556ccd2e24aa"
    "web01-write-logs" = "b4ceb612-9390-45b1-afb8-0959f324fd85"
    "web02-write-logs" = "02feb4dd-fd21-4860-9b26-ed1e2b9f58f2"
  }

  import_nic_ids = {
    for k, v in var.virtual_machines : k => "${local.sub}/resourceGroups/${v.resource_group_name}/providers/Microsoft.Network/networkInterfaces/${v.nic_name}"
  }

  import_lb_ids = {
    for k, lb in var.load_balancers : k => "${local.sub}/resourceGroups/${lb.resource_group_name}/providers/Microsoft.Network/loadBalancers/${lb.name}"
  }

  import_lb_rules = merge([
    for k, lb in var.load_balancers : {
      for rn, r in lb.rules : "${k}/${rn}" => { lb = k, rule = rn }
    }
  ]...)

  import_containers = merge([
    for k, sa in var.storage_accounts : {
      for c in sa.containers : "${k}/${c}" => {
        sa        = k
        container = c
        id        = "${local.sub}/resourceGroups/${sa.resource_group_name}/providers/Microsoft.Storage/storageAccounts/${sa.name}/blobServices/default/containers/${c}"
      }
    }
  ]...)
}

import {
  to = azurerm_ssh_public_key.this
  id = "${local.sub}/resourceGroups/${var.ssh_public_key.resource_group_name}/providers/Microsoft.Compute/sshPublicKeys/${var.ssh_public_key.name}"
}

import {
  for_each = var.virtual_machines
  to       = module.vm[each.key].azurerm_linux_virtual_machine.this
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Compute/virtualMachines/${each.key}"
}

import {
  for_each = var.virtual_machines
  to       = module.vm[each.key].azurerm_network_interface.this
  id       = local.import_nic_ids[each.key]
}

import {
  for_each = { for k, v in var.virtual_machines : k => v.asgs[0] if length(v.asgs) > 0 }
  to       = module.vm[each.key].azurerm_network_interface_application_security_group_association.this[each.value]
  id       = "${local.import_nic_ids[each.key]}|${data.azurerm_application_security_group.this[each.value].id}"
}

import {
  for_each = { for k, v in var.virtual_machines : k => v.load_balancer if v.load_balancer != null }
  to       = module.vm[each.key].azurerm_network_interface_backend_address_pool_association.this[each.value]
  id       = "${local.import_nic_ids[each.key]}/ipConfigurations/ipconfig1|${local.import_lb_ids[each.value]}/backendAddressPools/${var.load_balancers[each.value].backend_pool_name}"
}

import {
  for_each = { for k, lb in var.load_balancers : k => lb if lb.public_ip != null }
  to       = azurerm_public_ip.lb[each.key]
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Network/publicIPAddresses/${each.value.public_ip.name}"
}

import {
  for_each = var.load_balancers
  to       = module.lb[each.key].azurerm_lb.this
  id       = local.import_lb_ids[each.key]
}

import {
  for_each = var.load_balancers
  to       = module.lb[each.key].azurerm_lb_backend_address_pool.this
  id       = "${local.import_lb_ids[each.key]}/backendAddressPools/${each.value.backend_pool_name}"
}

import {
  for_each = var.load_balancers
  to       = module.lb[each.key].azurerm_lb_probe.this
  id       = "${local.import_lb_ids[each.key]}/probes/${each.value.probe.name}"
}

import {
  for_each = local.import_lb_rules
  to       = module.lb[each.value.lb].azurerm_lb_rule.this[each.value.rule]
  id       = "${local.import_lb_ids[each.value.lb]}/loadBalancingRules/${each.value.rule}"
}

import {
  to = azurerm_dns_a_record.apex
  id = "${local.sub}/resourceGroups/${var.public_dns_zone.resource_group_name}/providers/Microsoft.Network/dnsZones/${var.public_dns_zone.name}/A/@"
}

import {
  for_each = var.storage_accounts
  to       = module.storage[each.key].azurerm_storage_account.this
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Storage/storageAccounts/${each.value.name}"
}

import {
  for_each = local.import_containers
  to       = module.storage[each.value.sa].azurerm_storage_container.this[each.value.container]
  id       = each.value.id
}

import {
  for_each = var.private_endpoints
  to       = azurerm_private_endpoint.this[each.key]
  id       = "${local.sub}/resourceGroups/${each.value.resource_group_name}/providers/Microsoft.Network/privateEndpoints/${each.key}"
}

import {
  for_each = var.role_assignments
  to       = azurerm_role_assignment.this[each.key]
  id       = "${local.sub}/resourceGroups/${var.storage_accounts[each.value.storage_account].resource_group_name}/providers/Microsoft.Storage/storageAccounts/${var.storage_accounts[each.value.storage_account].name}/providers/Microsoft.Authorization/roleAssignments/${local.import_role_assignment_names[each.key]}"
}
