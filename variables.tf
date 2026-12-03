variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "name" {
  type        = string
  description = "Bucket name suffix; the bucket is zzkyrotpl-<name>."
}

variable "owner" {
  type        = string
  description = "Value of the bucket's owner tag."
  default     = "qa"
}
