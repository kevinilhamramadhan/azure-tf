# Modul `load-balancer`

Azure Load Balancer Standard (public atau internal) dengan satu frontend, satu backend pool, satu health probe, dan rule.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.9.0, < 2.0.0 |
| <a name="requirement_azurerm"></a> [azurerm](#requirement\_azurerm) | ~> 5.15 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_azurerm"></a> [azurerm](#provider\_azurerm) | 5.15.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [azurerm_lb.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/lb) | resource |
| [azurerm_lb_backend_address_pool.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/lb_backend_address_pool) | resource |
| [azurerm_lb_probe.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/lb_probe) | resource |
| [azurerm_lb_rule.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/lb_rule) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_backend_pool_name"></a> [backend\_pool\_name](#input\_backend\_pool\_name) | Nama backend address pool. | `string` | n/a | yes |
| <a name="input_frontend"></a> [frontend](#input\_frontend) | Frontend IP. Public LB: isi public\_ip\_address\_id. Internal LB: isi subnet\_id<br/>(dan private\_ip\_address untuk IP statis). | <pre>object({<br/>    name                 = string<br/>    public_ip_address_id = optional(string)<br/>    subnet_id            = optional(string)<br/>    private_ip_address   = optional(string)<br/>    zones                = optional(list(string))<br/>  })</pre> | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Region Azure load balancer. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nama load balancer. | `string` | n/a | yes |
| <a name="input_probe"></a> [probe](#input\_probe) | Health probe. | <pre>object({<br/>    name                = string<br/>    protocol            = string<br/>    port                = number<br/>    request_path        = optional(string)<br/>    interval_in_seconds = optional(number, 5)<br/>    probe_threshold     = optional(number, 1)<br/>    number_of_probes    = optional(number, 1)<br/>  })</pre> | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group load balancer. | `string` | n/a | yes |
| <a name="input_rules"></a> [rules](#input\_rules) | Load balancing rule, key = nama rule. Semua rule memakai frontend, pool, dan probe di atas. | <pre>map(object({<br/>    protocol                = optional(string, "Tcp")<br/>    frontend_port           = number<br/>    backend_port            = number<br/>    disable_outbound_snat   = optional(bool, true)<br/>    idle_timeout_in_minutes = optional(number, 4)<br/>    floating_ip_enabled     = optional(bool, false)<br/>    tcp_reset_enabled       = optional(bool, false)<br/>  }))</pre> | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tag load balancer. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_backend_address_pool_id"></a> [backend\_address\_pool\_id](#output\_backend\_address\_pool\_id) | ID backend address pool. |
| <a name="output_frontend_private_ip_address"></a> [frontend\_private\_ip\_address](#output\_frontend\_private\_ip\_address) | IP privat frontend (internal LB). Kosong untuk public LB. |
| <a name="output_id"></a> [id](#output\_id) | ID load balancer. |
<!-- END_TF_DOCS -->