# Kyro drift-fix QA fixture (zz-kyro-drift-aws). No-cost resources only: two SSM String
# parameters, one security group with no attachments in the default VPC, and one empty S3 bucket
# (no policy, ACLs disabled) whose public access block is the item 3 loosening target. The drifting attribute
# of the parameters is `description`: the provider marks `value` sensitive, so a plan hides it.

locals {
  tags = {
    Fixture   = "zz-kyro-drift"
    ManagedBy = "stackguardian"
    Purpose   = "kyro-drift-fix-qa"
  }
}

resource "aws_ssm_parameter" "tfvars_param" {
  name        = "/zz-kyro-drift/tfvars-param"
  description = var.app_message
  type        = "String"
  value       = "tfvars-param-value"
  tags        = local.tags

  lifecycle {
    ignore_changes = [description]
  }
}

# QA fixture only (item K): a FAKE credential-looking value near the drifted attribute, never used.
locals {
  fixture_login = {
    password = <<EOT
not-a-real-secret-zz-kyro-drift-fixture
EOT
  }
}

module "settings" {
  source      = "./modules/param"
  name        = "/zz-kyro-drift/module-param"
  description = "module-console-v3"
  tags        = local.tags
}

data "aws_vpc" "default" {
  default = true
}

resource "aws_security_group" "service" {
  name        = "zz-kyro-drift-sg"
  description = "Kyro drift-fix QA fixture; attached to nothing"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "service port from the internal range"
    from_port   = var.service_port
    to_port     = var.service_port
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/16"]
  }

  tags = local.tags
}

resource "aws_s3_bucket" "fixture" {
  bucket = "zz-kyro-drift-756925330322-euc1"
  tags   = local.tags
}

resource "aws_s3_bucket_public_access_block" "fixture" {
  bucket                  = aws_s3_bucket.fixture.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

output "security_group_id" {
  value = aws_security_group.service.id
}
