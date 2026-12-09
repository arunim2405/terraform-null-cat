# Kyro parity fixture F-moved (zz-kyro-parity-moved): no cloud, no provider. Applied with the resource at
# terraform_data.before; this commit renames it and adds a moved block, so a plan shows one move only.

moved {
  from = terraform_data.before
  to   = terraform_data.after
}

resource "terraform_data" "after" {
  input = "zz-kyro-parity-moved"
}

output "value" {
  value = terraform_data.after.output
}
