#!/bin/sh
set -e
"$1" import -var-file environments/sg.tfvars 'module.log_group["_aws_dynamodb_imports"].aws_cloudwatch_log_group.this' '/aws-dynamodb/imports'
"$1" import -var-file environments/sg.tfvars 'module.log_group["_aws_apigateway_welcome"].aws_cloudwatch_log_group.this' '/aws/apigateway/welcome'
"$1" import -var-file environments/sg.tfvars 'module.log_group["_orgs_test_arn_4_loggroups_default"].aws_cloudwatch_log_group.this' '/orgs/test-arn-4/loggroups/default'
