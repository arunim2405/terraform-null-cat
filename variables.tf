variable "region" {
  type    = string
  default = "eu-central-1"
}

variable "app_message" {
  type        = string
  description = "Description of the tfvars-defined SSM parameter."
}

variable "service_port" {
  type    = number
  default = 8443
}
