variable "name" {
  type = string
}

variable "log_group_class" {
  type    = string
  default = "STANDARD"
}

variable "retention_in_days" {
  type    = number
  default = null
}
