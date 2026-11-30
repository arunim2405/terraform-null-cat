variable "name" {
  type = string
}

variable "log_group_class" {
  type    = string
  default = null
}

variable "retention_in_days" {
  type    = number
  default = null
}

variable "kms_key_id" {
  type    = string
  default = null
}

variable "tags" {
  type    = map(string)
  default = {}
}
