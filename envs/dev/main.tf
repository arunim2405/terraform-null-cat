# Kyro parity fixture F-mono (zz-kyro-parity-mono): working dir envs/dev, a module two levels up, a binary
# file (lambda.zip) and a Latin-1 file (notes-latin1.txt) beside it. No cloud, no provider.

module "bucket" {
  source = "../../modules/bucket"
  name   = "zz-kyro-parity-mono-dev"
}

resource "terraform_data" "lambda" {
  input = filesha256("${path.module}/lambda.zip")
}

output "bucket" {
  value = module.bucket.name
}
