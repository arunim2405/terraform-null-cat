# Kyro template drift QA fixture (zz-kyro-tpl-mutator): its apply changes the tags of the bucket that
# zz-kyro-tpl-sgpub manages, out of band ("someone changed it in the console"). Bucket stays private.
# drift_case "set": drift_value is "key=value,key=value"; those tags are set on var.bucket, the others kept
# (used for the zz-kyro-tpl-a..d buckets of template /demo-org/zz-kyro-tpl-s3).

terraform {
  required_version = ">= 1.5.0"
}

variable "bucket" {
  type = string
}

variable "drift_case" {
  type    = string
  default = "manual"
  validation {
    condition     = contains(["manual", "restore", "set"], var.drift_case)
    error_message = "unknown drift_case"
  }
}

variable "drift_value" {
  type    = string
  default = "console-v1"
}

resource "terraform_data" "mutate" {
  triggers_replace = [var.bucket, var.drift_case, var.drift_value, timestamp()]

  provisioner "local-exec" {
    command = "python3 ${path.module}/mutate.py ${var.bucket} ${var.drift_case} ${var.drift_value}"
  }
}
