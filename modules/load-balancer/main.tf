resource "azurerm_lb" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  tags                = var.tags

  frontend_ip_configuration {
    name                          = var.frontend.name
    public_ip_address_id          = var.frontend.public_ip_address_id
    subnet_id                     = var.frontend.subnet_id
    private_ip_address            = var.frontend.private_ip_address
    private_ip_address_allocation = var.frontend.private_ip_address == null ? "Dynamic" : "Static"
    zones                         = var.frontend.zones
  }
}

resource "azurerm_lb_backend_address_pool" "this" {
  name            = var.backend_pool_name
  loadbalancer_id = azurerm_lb.this.id
}

resource "azurerm_lb_probe" "this" {
  name                = var.probe.name
  loadbalancer_id     = azurerm_lb.this.id
  protocol            = var.probe.protocol
  port                = var.probe.port
  request_path        = var.probe.request_path
  interval_in_seconds = var.probe.interval_in_seconds
  probe_threshold     = var.probe.probe_threshold
  number_of_probes    = var.probe.number_of_probes
}

resource "azurerm_lb_rule" "this" {
  for_each = var.rules

  name                           = each.key
  loadbalancer_id                = azurerm_lb.this.id
  frontend_ip_configuration_name = var.frontend.name
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this.id]
  probe_id                       = azurerm_lb_probe.this.id
  protocol                       = each.value.protocol
  frontend_port                  = each.value.frontend_port
  backend_port                   = each.value.backend_port
  # Outbound VM lewat NAT Gateway, bukan SNAT load balancer.
  disable_outbound_snat   = each.value.disable_outbound_snat
  idle_timeout_in_minutes = each.value.idle_timeout_in_minutes
  floating_ip_enabled     = each.value.floating_ip_enabled
  tcp_reset_enabled       = each.value.tcp_reset_enabled
}
