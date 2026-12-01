# Import satu kali (brownfield). Hapus file ini setelah `terraform apply` sukses.
locals {
  dns_rg = "/subscriptions/567cb998-ac5c-4fb8-a011-0c7119628d41/resourceGroups/rg-kopi-dns/providers/Microsoft.Network"
}

import {
  to = azurerm_dns_zone.parent
  id = "${local.dns_rg}/dnsZones/vine.my.id"
}

import {
  to = azurerm_dns_zone.app
  id = "${local.dns_rg}/dnsZones/kopi.vine.my.id"
}

import {
  to = azurerm_dns_zone.dev
  id = "${local.dns_rg}/dnsZones/dev.kopi.vine.my.id"
}

import {
  to = azurerm_dns_ns_record.app_delegation
  id = "${local.dns_rg}/dnsZones/vine.my.id/NS/kopi"
}

import {
  to = azurerm_dns_ns_record.dev_delegation
  id = "${local.dns_rg}/dnsZones/kopi.vine.my.id/NS/dev"
}

import {
  for_each = var.app_cname_records
  to       = azurerm_dns_cname_record.app[each.key]
  id       = "${local.dns_rg}/dnsZones/kopi.vine.my.id/CNAME/${each.key}"
}

import {
  to = azurerm_dns_txt_record.app_spf
  id = "${local.dns_rg}/dnsZones/kopi.vine.my.id/TXT/@"
}

import {
  to = azurerm_dns_txt_record.app_dmarc
  id = "${local.dns_rg}/dnsZones/kopi.vine.my.id/TXT/_dmarc"
}

import {
  for_each = var.dev_a_records
  to       = azurerm_dns_a_record.dev[each.key]
  id       = "${local.dns_rg}/dnsZones/dev.kopi.vine.my.id/A/${each.key}"
}

import {
  to = azurerm_private_dns_zone.internal
  id = "${local.dns_rg}/privateDnsZones/kopi.internal"
}
