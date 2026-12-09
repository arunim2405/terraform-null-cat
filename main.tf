# Kyro parity fixture F-var (zz-kyro-parity-var): one private, empty S3 bucket in the QA account.
# Its Environment tag comes from terraform.tfvars and its Owner tag from a variable default, so accepting the
# drift made by the zz-kyro-drift-aws-mutator case s3var_manual means editing only those two values.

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

variable "environment" {
  type = string
}

variable "owner" {
  type    = string
  default = "platform-team"
}

data "aws_caller_identity" "current" {}

locals {
  bucket = "zz-kyro-parity-var-${data.aws_caller_identity.current.account_id}-euc1"
  tags = {
    Fixture     = "zz-kyro-parity-var"
    ManagedBy   = "stackguardian"
    Environment = var.environment
    Owner       = var.owner
  }
}

resource "aws_s3_bucket" "this" {
  bucket = local.bucket
  tags   = local.tags
}

resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}

output "bucket_name" {
  value = aws_s3_bucket.this.bucket
}
