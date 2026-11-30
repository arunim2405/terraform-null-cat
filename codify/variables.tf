variable "aws_region" {
  type    = string
  default = "eu-central-1"
}

variable "log_groups" {
  type = map(object({
    name              = string
    log_group_class   = optional(string)
    retention_in_days = optional(number)
    kms_key_id        = optional(string)
    tags              = optional(map(string), {})
  }))
  default = {}
}
