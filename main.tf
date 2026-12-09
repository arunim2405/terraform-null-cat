# Kyro parity fixture F-moved (zz-kyro-parity-moved): no cloud, no provider. Applied with the resource at
# terraform_data.before; the next commit renames it and adds a moved block, so a plan shows one move only.

resource "terraform_data" "before" {
  input = "zz-kyro-parity-moved"
}

output "value" {
  value = terraform_data.before.output
}
