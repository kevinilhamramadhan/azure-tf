# Modul `linux-virtual-machine`

VM Linux (Ubuntu 24.04, Trusted Launch, SSH key saja) beserta NIC, asosiasi ASG, dan backend pool load balancer.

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
| [azurerm_linux_virtual_machine.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/linux_virtual_machine) | resource |
| [azurerm_network_interface.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_interface) | resource |
| [azurerm_network_interface_application_security_group_association.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_interface_application_security_group_association) | resource |
| [azurerm_network_interface_backend_address_pool_association.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/network_interface_backend_address_pool_association) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_accelerated_networking_enabled"></a> [accelerated\_networking\_enabled](#input\_accelerated\_networking\_enabled) | Aktifkan accelerated networking di NIC. | `bool` | `true` | no |
| <a name="input_admin_ssh_public_key"></a> [admin\_ssh\_public\_key](#input\_admin\_ssh\_public\_key) | Public key SSH untuk admin. Login password dimatikan. | `string` | n/a | yes |
| <a name="input_admin_username"></a> [admin\_username](#input\_admin\_username) | Username admin Linux. | `string` | `"azureuser"` | no |
| <a name="input_application_security_group_ids"></a> [application\_security\_group\_ids](#input\_application\_security\_group\_ids) | Map label => ID application security group yang dipasang ke NIC. | `map(string)` | `{}` | no |
| <a name="input_ip_forwarding_enabled"></a> [ip\_forwarding\_enabled](#input\_ip\_forwarding\_enabled) | Aktifkan IP forwarding di NIC (wajib untuk NVA/router). | `bool` | `false` | no |
| <a name="input_load_balancer_backend_pool_ids"></a> [load\_balancer\_backend\_pool\_ids](#input\_load\_balancer\_backend\_pool\_ids) | Map label => ID backend pool load balancer yang memuat NIC ini. | `map(string)` | `{}` | no |
| <a name="input_location"></a> [location](#input\_location) | Region Azure VM. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nama VM (juga dipakai sebagai hostname). | `string` | n/a | yes |
| <a name="input_nic_name"></a> [nic\_name](#input\_nic\_name) | Nama NIC. Default <name>-nic. Diisi eksplisit untuk NIC yang sudah ada (nama buatan portal). | `string` | `null` | no |
| <a name="input_os_disk_size_gb"></a> [os\_disk\_size\_gb](#input\_os\_disk\_size\_gb) | Ukuran disk OS (GB). | `number` | `30` | no |
| <a name="input_os_disk_storage_account_type"></a> [os\_disk\_storage\_account\_type](#input\_os\_disk\_storage\_account\_type) | Tipe disk OS. | `string` | `"StandardSSD_LRS"` | no |
| <a name="input_private_ip_address"></a> [private\_ip\_address](#input\_private\_ip\_address) | IP privat statis. null = alokasi dinamis. | `string` | `null` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group VM dan NIC. | `string` | n/a | yes |
| <a name="input_size"></a> [size](#input\_size) | Ukuran VM. | `string` | `"Standard_B2ats_v2"` | no |
| <a name="input_source_image_reference"></a> [source\_image\_reference](#input\_source\_image\_reference) | Image marketplace VM. | <pre>object({<br/>    publisher = string<br/>    offer     = string<br/>    sku       = string<br/>    version   = string<br/>  })</pre> | <pre>{<br/>  "offer": "ubuntu-24_04-lts",<br/>  "publisher": "canonical",<br/>  "sku": "server",<br/>  "version": "latest"<br/>}</pre> | no |
| <a name="input_subnet_id"></a> [subnet\_id](#input\_subnet\_id) | ID subnet untuk NIC. | `string` | n/a | yes |
| <a name="input_system_assigned_identity_enabled"></a> [system\_assigned\_identity\_enabled](#input\_system\_assigned\_identity\_enabled) | Aktifkan system-assigned managed identity. | `bool` | `false` | no |
| <a name="input_tags"></a> [tags](#input\_tags) | Tag untuk NIC dan VM. | `map(string)` | `{}` | no |
| <a name="input_zone"></a> [zone](#input\_zone) | Availability zone VM. null = tanpa zone (regional). | `string` | `null` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | ID VM. |
| <a name="output_name"></a> [name](#output\_name) | Nama VM. |
| <a name="output_network_interface_id"></a> [network\_interface\_id](#output\_network\_interface\_id) | ID NIC VM. |
| <a name="output_principal_id"></a> [principal\_id](#output\_principal\_id) | Object ID system-assigned managed identity (null kalau tidak aktif). |
| <a name="output_private_ip_address"></a> [private\_ip\_address](#output\_private\_ip\_address) | IP privat VM. |
<!-- END_TF_DOCS -->