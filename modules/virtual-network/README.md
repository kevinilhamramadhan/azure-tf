# Modul `virtual-network`

Virtual network beserta subnet, service endpoint, dan asosiasi NSG/route table per subnet.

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
| [azurerm_subnet.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet) | resource |
| [azurerm_subnet_network_security_group_association.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_network_security_group_association) | resource |
| [azurerm_subnet_route_table_association.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/subnet_route_table_association) | resource |
| [azurerm_virtual_network.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/virtual_network) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_address_space"></a> [address\_space](#input\_address\_space) | Daftar CIDR address space VNet. | `list(string)` | n/a | yes |
| <a name="input_location"></a> [location](#input\_location) | Region Azure VNet. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nama virtual network. | `string` | n/a | yes |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group tempat VNet dibuat. | `string` | n/a | yes |
| <a name="input_subnet_network_security_group_ids"></a> [subnet\_network\_security\_group\_ids](#input\_subnet\_network\_security\_group\_ids) | Map nama subnet => ID NSG yang dipasang ke subnet itu. | `map(string)` | `{}` | no |
| <a name="input_subnet_route_table_ids"></a> [subnet\_route\_table\_ids](#input\_subnet\_route\_table\_ids) | Map nama subnet => ID route table yang dipasang ke subnet itu. | `map(string)` | `{}` | no |
| <a name="input_subnets"></a> [subnets](#input\_subnets) | Subnet di VNet, key = nama subnet. | <pre>map(object({<br/>    address_prefixes                  = list(string)<br/>    default_outbound_access_enabled   = optional(bool, false)<br/>    private_endpoint_network_policies = optional(string, "Disabled")<br/>    service_endpoints                 = optional(list(string), [])<br/>    service_endpoint_policy_ids       = optional(list(string))<br/>  }))</pre> | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tag yang dipasang ke VNet. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | ID virtual network. |
| <a name="output_name"></a> [name](#output\_name) | Nama virtual network. |
| <a name="output_subnet_ids"></a> [subnet\_ids](#output\_subnet\_ids) | Map nama subnet => ID subnet. |
<!-- END_TF_DOCS -->