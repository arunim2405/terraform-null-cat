# Kyro hybrid (kh1) masking fixture (zz-kyro-hybrid-canary): terraform_data only, no cloud resources.
# Every canary value comes from the workflow's environment (TF_VAR_*), never from this code.

terraform {
  required_version = ">= 1.5.0"
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "api_token" {
  type = string
}

variable "note" {
  type = string
}

resource "terraform_data" "canary" {
  input = {
    db_password = var.db_password # sensitive variable
    api_token   = var.api_token   # not sensitive, secret-like key name
    note        = var.note        # plain attribute
  }
}

output "note" {
  value = terraform_data.canary.output.note
}
