log_groups = {
  _aws_dynamodb_imports = {
    name              = "/aws-dynamodb/imports"
    log_group_class   = "STANDARD"
    retention_in_days = 90
  }
  _aws_apigateway_welcome = {
    name            = "/aws/apigateway/welcome"
    log_group_class = "STANDARD"
  }
  _orgs_test_arn_4_loggroups_default = {
    name              = "/orgs/test-arn-4/loggroups/default"
    log_group_class   = "STANDARD"
    retention_in_days = 90
    kms_key_id        = "arn:aws:kms:eu-central-1:756925330322:key/mrk-04182acd036245b694dc0800959e2d64"
    tags = {
      "platform:orgs"      = "/orgs/test-arn-4"
      "Resource-Type"      = "QA"
      "platform:loggroups" = "/orgs/test-arn-4/loggroups/default"
    }
  }
}
