# Kyro drift-fix manual-test fixture (zz-kyro-drift-s3): one private, empty S3 bucket in the QA account.
# Drift it with the zz-kyro-drift-aws-mutator workflow (TF_VAR_drift_case=s3_manual), then run a drift check.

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
  type    = string
  default = "qa"
}

data "aws_caller_identity" "current" {}

locals {
  bucket = "zz-kyro-drift-s3-${data.aws_caller_identity.current.account_id}-euc1"
  tags = {
    Fixture     = "zz-kyro-drift-s3"
    ManagedBy   = "stackguardian"
    Environment = var.environment
    Owner       = "platform-team"
  }
}

resource "aws_s3_bucket" "this" {
  bucket = local.bucket
  tags   = local.tags

  lifecycle {
    ignore_changes = [tags, tags_all]
  }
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

  lifecycle {
    ignore_changes = [versioning_configuration[0].status]
  }
}

output "bucket_name" {
  value = aws_s3_bucket.this.bucket
}
