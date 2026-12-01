resource "azurerm_network_security_group" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
}

# Rule dibuat sebagai resource terpisah (bukan blok inline security_rule) supaya
# menambah/mengubah satu rule tidak menulis ulang seluruh NSG. Jangan dicampur dengan inline rule.
resource "azurerm_network_security_rule" "this" {
  for_each = var.rules

  name                                       = each.key
  resource_group_name                        = var.resource_group_name
  network_security_group_name                = azurerm_network_security_group.this.name
  priority                                   = each.value.priority
  direction                                  = each.value.direction
  access                                     = each.value.access
  protocol                                   = each.value.protocol
  description                                = each.value.description
  source_port_range                          = each.value.source_port_range
  destination_port_range                     = each.value.destination_port_range
  destination_port_ranges                    = each.value.destination_port_ranges
  source_address_prefix                      = each.value.source_address_prefix
  destination_address_prefix                 = each.value.destination_address_prefix
  source_application_security_group_ids      = each.value.source_application_security_group_ids
  destination_application_security_group_ids = each.value.destination_application_security_group_ids
}
