variable "name" {
  type = string
}

variable "value" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

resource "aws_ssm_parameter" "this" {
  name           = var.name
  type           = "String"
  insecure_value = var.value
  tags           = var.tags
}

output "name" {
  value = aws_ssm_parameter.this.name
}
