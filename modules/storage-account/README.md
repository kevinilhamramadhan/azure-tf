# Modul `storage-account`

Storage account StorageV2 dengan baseline keamanan: tanpa access key, tanpa akses anonim, TLS 1.2, firewall default Deny, soft delete.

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
| [azurerm_storage_account.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_account) | resource |
| [azurerm_storage_container.this](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs/resources/storage_container) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_allowed_subnet_ids"></a> [allowed\_subnet\_ids](#input\_allowed\_subnet\_ids) | Subnet yang diizinkan firewall storage (butuh service endpoint Microsoft.Storage di subnet). | `list(string)` | `[]` | no |
| <a name="input_blob_soft_delete_retention_days"></a> [blob\_soft\_delete\_retention\_days](#input\_blob\_soft\_delete\_retention\_days) | Retensi soft delete blob dan container (hari). | `number` | `7` | no |
| <a name="input_containers"></a> [containers](#input\_containers) | Nama container blob yang dibuat (semuanya private). | `set(string)` | `[]` | no |
| <a name="input_location"></a> [location](#input\_location) | Region Azure storage account. | `string` | n/a | yes |
| <a name="input_name"></a> [name](#input\_name) | Nama storage account (3-24 huruf kecil/angka, unik global). | `string` | n/a | yes |
| <a name="input_public_network_access_enabled"></a> [public\_network\_access\_enabled](#input\_public\_network\_access\_enabled) | false = endpoint publik dimatikan total (akses hanya lewat private endpoint). | `bool` | `false` | no |
| <a name="input_replication_type"></a> [replication\_type](#input\_replication\_type) | Tipe replikasi (LRS, ZRS, GRS, ...). | `string` | `"LRS"` | no |
| <a name="input_resource_group_name"></a> [resource\_group\_name](#input\_resource\_group\_name) | Resource group storage account. | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tag storage account. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_id"></a> [id](#output\_id) | ID storage account. |
| <a name="output_name"></a> [name](#output\_name) | Nama storage account. |
| <a name="output_primary_blob_endpoint"></a> [primary\_blob\_endpoint](#output\_primary\_blob\_endpoint) | Endpoint blob (https://<nama>.blob.core.windows.net/). |
<!-- END_TF_DOCS -->