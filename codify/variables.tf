variable "log_groups" {
  type = map(object({
    name              = string
    log_group_class   = optional(string, "STANDARD")
    retention_in_days = optional(number)
  }))
  default = {}
}
