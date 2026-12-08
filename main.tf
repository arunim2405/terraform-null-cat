# Kyro V1.5 fixture (zz-kyro-v15-*): terraform_data only, no cloud resources, no secrets.

terraform {
  required_version = ">= 1.5.0"
}

variable "note" {
  type    = string
  default = "kh15-upstream"
}

resource "terraform_data" "kh15" {
  input = {
    note = var.note
  }
}

output "note" {
  value = terraform_data.kh15.output.note
}
