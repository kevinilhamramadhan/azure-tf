resource_group_name = "rg-kopi-dns"

parent_zone_name = "vine.my.id"
app_subdomain    = "kopi"
dev_subdomain    = "dev"

app_cname_records = {
  "www"      = "kopi.vine.my.id"
  "api-docs" = "kopi.vine.my.id"
}

dev_a_records = {
  "test" = ["10.10.10.10"]
}

private_zone_name = "kopi.internal"
