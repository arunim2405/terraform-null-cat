variable "name" {
  type = string
}

variable "description" {
  type = string
}

variable "tags" {
  type    = map(string)
  default = {}
}

resource "aws_ssm_parameter" "this" {
  name        = var.name
  description = var.description
  type        = "String"
  value       = "module-param-value"
  tags        = var.tags

  lifecycle {
    ignore_changes = [description]
  }
}

output "name" {
  value = aws_ssm_parameter.this.name
}
