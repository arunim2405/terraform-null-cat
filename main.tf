# Kyro drift-fix QA fixture (zz-kyro-drift-tofu), OpenTofu: one SSM String parameter (no cost).
# The drifting attribute is `description` (the provider marks `value` sensitive).
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-central-1"
}

resource "aws_ssm_parameter" "tofu_param" {
  name        = "/zz-kyro-drift/tofu-param"
  description = "tofu-v1"
  type        = "String"
  value       = "tofu-param-value"
  tags = {
    Fixture   = "zz-kyro-drift"
    ManagedBy = "stackguardian"
    Purpose   = "kyro-drift-fix-qa"
  }
}
