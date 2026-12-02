#!/bin/sh
set -e
"$1" import -var-file environments/sg.tfvars 'module.log_group["aws_apigateway_welcome"].aws_cloudwatch_log_group.this' '/aws/apigateway/welcome'
