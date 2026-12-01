# azure-tf: Infrastructure as Code Lab v2 "Kopi Order"

Kode Terraform untuk arsitektur hub-spoke AZ-104 Lab v2 (aplikasi pemesanan kopi). Resource awalnya
dibuat lewat portal, lalu di-**import** ke Terraform. Mulai sekarang Terraform jadi satu-satunya sumber kebenaran.

```
Internet ─► pip-lb-kopi-web ─► lb-kopi-web ─► vm-web01 (zone 1) / vm-web02 (zone 2)   [vnet-kopi-spoke-web, East Asia]
                                                   │  /api/* (UDR → NVA)
                                                   ▼
                                     vm-nva01 10.40.0.132 (IP forwarding)              [vnet-kopi-hub, East Asia]
                                                   │  (global peering)
                                                   ▼
                              lb-kopi-api 10.40.2.10 ─► vm-api01 ─► vm-db01 10.40.2.20  [vnet-kopi-spoke-api, Korea Central]
                                                           └─► pe-stkopidata 10.40.2.5 ─► stkopidata (foto menu)
vm-web01/02 ─► service endpoint ─► stkopilog (log nginx)
DNS: registrar → vine.my.id → kopi.vine.my.id (apex alias ke pip-lb-kopi-web) → dev.kopi.vine.my.id
```

## Struktur

```
.
├── modules/                       # Modul reusable (tanpa provider, tanpa nilai lab)
│   ├── virtual-network/           #   VNet + subnet + asosiasi NSG/route table
│   ├── network-security-group/    #   NSG + rule (mendukung ASG)
│   ├── linux-virtual-machine/     #   NIC + VM Linux + asosiasi ASG/backend pool
│   ├── load-balancer/             #   LB Standard public/internal
│   └── storage-account/           #   Storage account dengan baseline keamanan
├── stacks/                        # Root module = unit deploy, masing-masing punya state sendiri
│   ├── common.tfvars              #   Tag wajib (dipakai semua stack)
│   ├── 00-foundation/             #   Resource group + Azure Policy
│   ├── 10-dns/                    #   Zone DNS publik & private (permanen)
│   ├── 20-network/                #   VNet, peering, NSG, ASG, UDR, NAT, Bastion, private DNS link
│   └── 30-workload/               #   VM, LB, storage, private endpoint, RBAC, record apex
├── .tflint.hcl                    # Aturan linter
└── .github/workflows/terraform-ci.yml   # CI: fmt, validate, tflint, checkov
```

Urutan dependensi: `00-foundation` → `10-dns` → `20-network` → `30-workload`. Stack yang lebih belakang membaca
resource stack sebelumnya dengan **data source** berdasarkan nama, bukan membaca file state-nya.

## Prasyarat

| Tool | Versi | Kegunaan |
| ---- | ----- | -------- |
| Terraform | >= 1.9 (diuji 1.17.2) | Engine IaC |
| Azure CLI | terbaru | Login (`az login`) yang dipakai provider |
| TFLint + ruleset azurerm | 0.66.0 / 0.33.0 | Linter |
| Checkov | 3.4.14 | Pemindai keamanan/misconfiguration |
| terraform-docs | 0.25.1 | Generate tabel input/output di README modul |

Login dan pilih subscription:

```bash
az login
export ARM_SUBSCRIPTION_ID=567cb998-ac5c-4fb8-a011-0c7119628d41
```

## Alur kerja sehari-hari

Per stack, berurutan:

```bash
cd stacks/20-network
terraform init
terraform plan -var-file=../common.tfvars -out=tfplan
terraform apply tfplan
```

Selalu `apply` dari file plan yang sudah dibaca, supaya yang dijalankan persis sama dengan yang direview.

## Import (satu kali, brownfield)

Setiap stack punya `imports.tf` berisi blok `import {}`. Saat `plan` pertama, Terraform membaca resource yang
sudah ada di Azure dan menampilkan selisihnya dengan kode. Target: **0 to add, 0 to destroy**, hanya update
kecil yang memang disengaja. Setelah `apply` sukses, hapus `imports.tf` dan commit.

Hasil plan saat kode ini dibuat (2 Des 2026):

| Stack | Import | Add | Change | Destroy | Isi perubahan |
| ----- | -----: | --: | -----: | ------: | ------------- |
| 00-foundation | 7 | 0 | 5 | 0 | Tag `owner`/`env` di RG |
| 10-dns | 11 | 0 | 7 | 0 | Tag, DMARC jadi 1 string |
| 20-network | 58 | 0 | 7 | 0 | Tag |
| 30-workload | 37 | 0 | 3 | 0 | Hardening storage, tag record apex |

## Mode hemat

Di `stacks/20-network/terraform.tfvars`, ubah `enabled` di `nat_gateways` / `bastion` lalu apply. NAT dibutuhkan
saat VM perlu internet (apt/pip). Bastion hanya saat perlu SSH interaktif.

Zone DNS, public IP LB, dan storage account memakai `prevent_destroy`. Menghapusnya harus disengaja (hapus
blok `lifecycle` dulu), karena zone baru bisa mendapat name server berbeda dan delegasi di registrar akan rusak.

## State

State disimpan **lokal** (`terraform.tfstate` di tiap stack, tidak di-commit). Konsekuensinya:

- Back up file state (misalnya ke OneDrive). Kalau hilang, resource harus di-import ulang.
- Jangan menjalankan dua `apply` bersamaan pada stack yang sama.

Upgrade ke kerja tim/CI: tambahkan backend `azurerm` (storage account khusus state, `use_azuread_auth = true`,
versioning + soft delete), lalu `terraform init -migrate-state`.

## Pemeriksaan lokal (sama dengan CI)

```bash
terraform fmt -check -recursive
tflint --init && tflint --recursive --config "$PWD/.tflint.hcl"
checkov -d . --framework terraform --compact --quiet
```

Pengecualian Checkov ditulis inline (`#checkov:skip=ID:alasan`) di samping resource yang bersangkutan.
