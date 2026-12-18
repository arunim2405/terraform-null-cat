# Kyro drift-fix QA fixture (zz-kyro-drift-aws-mutator): its apply changes zz-kyro-drift-aws's live
# values out of band ("someone changed it in the console"). One case per run: TF_VAR_drift_case.
# The shared runner has boto3 but no aws CLI, so mutate.py does the calls.

terraform {
  required_version = ">= 1.5.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "drift_case" {
  type    = string
  default = "probe"
  validation {
    condition     = contains(["probe", "params", "param_tfvars", "param_module", "sg_open", "sg_close", "s3_unblock", "s3_block", "param_tofu", "s3_manual", "s3_restore", "s3demo_manual", "s3demo_restore", "s3fresh_manual", "s3fresh_restore", "s3var_manual", "s3var_restore", "s3user_manual", "s3user_restore", "s3set_manual", "s3set_restore"], var.drift_case)
    error_message = "unknown drift_case"
  }
}

variable "drift_value" {
  type    = string
  default = "console-v1"
}

variable "service_port" {
  type    = number
  default = 8443
}

resource "terraform_data" "mutate" {
  triggers_replace = [var.drift_case, var.drift_value, timestamp()]

  provisioner "local-exec" {
    command = "python3 ${path.module}/mutate.py ${var.drift_case} ${var.drift_value} ${var.region} ${var.service_port}"
  }
}

output "drift_case" {
  value = var.drift_case
}
