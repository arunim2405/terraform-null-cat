variable "name" {
  type = string
}

resource "terraform_data" "bucket" {
  input = { name = var.name, kind = "bucket" }
}

output "name" {
  value = terraform_data.bucket.output.name
}
