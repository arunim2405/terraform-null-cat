# Kyro drift-fix QA fixture (zz-kyro-drift-aws-mutator): its apply changes zz-kyro-drift-aws's live
# values out of band ("someone changed it in the console"). One case per run: TF_VAR_drift_case.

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
    condition     = contains(["probe", "params", "param_tfvars", "param_module", "sg_open", "sg_close"], var.drift_case)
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

data "aws_security_group" "target" {
  count = contains(["sg_open", "sg_close"], var.drift_case) ? 1 : 0
  name  = "zz-kyro-drift-sg"
}

locals {
  r      = "--region ${var.region}"
  sg_id  = length(data.aws_security_group.target) > 0 ? data.aws_security_group.target[0].id : ""
  perm   = "IpProtocol=tcp,FromPort=${var.service_port},ToPort=${var.service_port}"
  tfvars = "aws ssm put-parameter ${local.r} --name /zz-kyro-drift/tfvars-param --type String --overwrite --value tfvars-${var.drift_value}"
  module = "aws ssm put-parameter ${local.r} --name /zz-kyro-drift/module-param --type String --overwrite --value module-${var.drift_value}"
  commands = {
    probe        = "set -x; command -v aws; aws --version; python3 -c 'import boto3; print(boto3.__version__)'; aws sts get-caller-identity --query Arn --output text; true"
    params       = "set -e; ${local.tfvars}; ${local.module}"
    param_tfvars = "set -e; ${local.tfvars}"
    param_module = "set -e; ${local.module}"
    sg_open      = "set -e; aws ec2 revoke-security-group-ingress ${local.r} --group-id ${local.sg_id} --ip-permissions '${local.perm},IpRanges=[{CidrIp=10.0.0.0/16}]' || true; aws ec2 authorize-security-group-ingress ${local.r} --group-id ${local.sg_id} --ip-permissions '${local.perm},IpRanges=[{CidrIp=0.0.0.0/0}]'"
    sg_close     = "set -e; aws ec2 revoke-security-group-ingress ${local.r} --group-id ${local.sg_id} --ip-permissions '${local.perm},IpRanges=[{CidrIp=0.0.0.0/0}]' || true; aws ec2 authorize-security-group-ingress ${local.r} --group-id ${local.sg_id} --ip-permissions '${local.perm},IpRanges=[{CidrIp=10.0.0.0/16}]' || true"
  }
}

resource "terraform_data" "mutate" {
  triggers_replace = [var.drift_case, var.drift_value, timestamp()]

  provisioner "local-exec" {
    command = local.commands[var.drift_case]
  }
}

output "drift_case" {
  value = var.drift_case
}
