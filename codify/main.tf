module "log_group" {
  source   = "./modules/log_group"
  for_each = var.log_groups

  name              = each.value.name
  log_group_class   = each.value.log_group_class
  retention_in_days = each.value.retention_in_days
  kms_key_id        = each.value.kms_key_id
  tags              = each.value.tags
}
