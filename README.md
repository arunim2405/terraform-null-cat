# zz-kyro-parity-var

Kyro parity QA fixture F-var. Drift: mutator case `s3var_manual` (Environment=prod, Owner=console-user); `s3var_restore` resets.
Accepting the drift = `environment = "prod"` in terraform.tfvars and `default = "console-user"` for `owner`.

e2e 2026-12-25: unrelated commit pushed while Kyro's workspace was open
