# Kyro template drift QA fixture (template /demo-org/zz-kyro-tpl-s3): one empty S3 bucket per workflow.
# Comment added after tag zz-kyro-tpl-v1 so the branch is ahead of the tag in this file.
# Tag `team` is hardcoded here; tag `owner` comes from an input. Drift it with the zz-kyro-tpl-mutator workflow.

resource "aws_s3_bucket" "this" {
  bucket        = "zzkyrotpl-${var.name}"
  force_destroy = true
  tags = {
    team  = "payments"
    owner = var.owner
  }
}

output "bucket_name" {
  value = aws_s3_bucket.this.bucket
}
