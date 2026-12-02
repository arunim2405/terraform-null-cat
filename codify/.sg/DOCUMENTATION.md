# Global Settings — Terraform/OpenTofu Documentation

## 1. Overview

This stack manages AWS CloudWatch Logs configuration in account `756925330322`, region `eu-central-1`. It currently manages a single resource: the CloudWatch log group `/aws/apigateway/welcome`.

The code was generated from discovered cloud resources (see `/mnt/sg_workspace/artifacts/resources.json`), imported into Terraform state with `imports.sh`, and reconciled until `plan` reported no changes. The final reconciliation result is recorded as **plan summary unavailable**, so the zero-change outcome is not independently confirmed in this document. Re-run `plan` to verify it (see section 5).

## 2. Resources

| Terraform address | Provider type | Real-world name / ID | Purpose |
|---|---|---|---|
| `module.log_group["aws_apigateway_welcome"].aws_cloudwatch_log_group.this` | `aws_cloudwatch_log_group` | `/aws/apigateway/welcome` (ARN `arn:aws:logs:eu-central-1:756925330322:log-group:/aws/apigateway/welcome`) | Log group receiving logs for the API Gateway "welcome" API. Standard class, no retention policy set. |

Discovery metadata for this resource: service `logs`, CSP `aws`, integration `/integrations/aws-qa-2`, created 2024-09-05, 109 stored bytes at scan time, no metric filters, no KMS key, no tags.

## 3. Module structure

### Root module (`/`)

- `versions.tf` — requires the `hashicorp/aws` provider. No version constraint is declared here; the version is pinned by `.terraform.lock.hcl`.
- `providers.tf` — configures `provider "aws"` with `region = "eu-central-1"`.
- `main.tf` — calls the local module `./modules/log_group` once per entry of `var.log_groups` using `for_each`. Keys are the map keys (e.g. `aws_apigateway_welcome`).
- `variables.tf` — declares `log_groups` (see section 6).
- `outputs.tf` — present but empty; no outputs are exported.
- `environments/sg.tfvars` — the environment values file (see section 5).
- `imports.sh` — one-shot import script (see section 4).

### Local module: `modules/log_group`

- `main.tf` — declares one `aws_cloudwatch_log_group` named `this`, with `name`, `log_group_class`, and `retention_in_days` taken from module variables.
- `variables.tf` — `name` (string, required), `log_group_class` (string, default `"STANDARD"`), `retention_in_days` (number, default `null`).
- `outputs.tf` — exports `name` (the log group name).

### External (`git::`) modules

None. The root module calls only the local `./modules/log_group` module.

## 4. How import works

`imports.sh` takes the path to the IaC binary as its first argument and runs one import:

```sh
sh imports.sh /tmp/tmp.BmJBJj/tofu
```

which executes:

```sh
<binary> import -var-file environments/sg.tfvars \
  'module.log_group["aws_apigateway_welcome"].aws_cloudwatch_log_group.this' \
  '/aws/apigateway/welcome'
```

The script maps the module-qualified Terraform address to the cloud ID (the log group name, which is the import ID for this resource type). It has already been run once to populate state, so **it does not need to be re-run** under normal use.

To re-import a single resource if state is lost, run the same command directly (from the working directory):

```sh
/tmp/tmp.BmJBJj/tofu import -var-file environments/sg.tfvars \
  'module.log_group["aws_apigateway_welcome"].aws_cloudwatch_log_group.this' \
  '/aws/apigateway/welcome'
```

Run `init` first (section 5) so the provider is available. Afterwards, confirm with `plan`.

## 5. How to use the code

Run all commands from the working directory.

Initialize providers and modules:

```sh
/tmp/tmp.BmJBJj/tofu init
```

Plan using the environment values file:

```sh
/tmp/tmp.BmJBJj/tofu plan -var-file=environments/sg.tfvars
```

Apply:

```sh
/tmp/tmp.BmJBJj/tofu apply -var-file=environments/sg.tfvars
```

### Targeting another environment (e.g. dev → prod)

No `.tf` edits are required:

1. Copy the values file, for example `cp environments/sg.tfvars environments/prod.tfvars`.
2. Edit the copy's values (log group names, classes, retention, etc.) for the target environment.
3. Plan and apply with the new file:

   ```sh
   /tmp/tmp.BmJBJj/tofu plan  -var-file=environments/prod.tfvars
   /tmp/tmp.BmJBJj/tofu apply -var-file=environments/prod.tfvars
   ```

Note: the provider region is hard-coded to `eu-central-1` in `providers.tf`. Changing regions for another environment requires editing that file. Also, `imports.sh` references `environments/sg.tfvars` and the `aws_apigateway_welcome` key; adapt it if you import into a different environment.

## 6. Variables

### `log_groups` (root, `variables.tf`)

Type: `map(object({ name = string, log_group_class = optional(string, "STANDARD"), retention_in_days = optional(number) }))`. Default: `{}`.

Each map entry creates one log group module instance. Current value in `environments/sg.tfvars`:

```hcl
log_groups = {
  aws_apigateway_welcome = {
    name            = "/aws/apigateway/welcome"
    log_group_class = "STANDARD"
  }
}
```

- `name` — the CloudWatch log group name.
- `log_group_class` — `STANDARD` or `INFREQUENT_ACCESS`; defaults to `STANDARD`.
- `retention_in_days` — optional retention period in days; omitted (never expire) in the current configuration.

### Module variables (`modules/log_group/variables.tf`)

These are fed from `log_groups` and are not set directly by the user: `name`, `log_group_class` (default `STANDARD`), `retention_in_days` (default `null`).

### Sensitive variables

**None.** The code declares no `sensitive` variables and no `secrets.auto.tfvars` file is referenced. No secret values are required to plan or apply this stack. If you later add sensitive variables, supply their values via a `secrets.auto.tfvars` file or `-var` flags before planning.

## 7. Infrastructure graph

```
provider "aws" (eu-central-1)
└── module.log_group["aws_apigateway_welcome"]      (for_each key)
    └── aws_cloudwatch_log_group.this               (name = "/aws/apigateway/welcome")
```

There are no cross-resource references in this stack. The only dependency is the provider. The module exports `name`, which the root does not consume.

## 8. Notable decisions & caveats

- **Handoff file absent.** `.sg_scratch/handoff.md` does not exist, so this section is derived from the code, not from a handoff record. No `lifecycle { ignore_changes }` decisions, placeholders, or suspected drift were recorded.
- **Plan result unknown.** The final reconciliation summary is "plan summary unavailable". The documented zero-change state has not been verified here.
- **Resource decomposition.** A single reusable module wraps `aws_cloudwatch_log_group`, instantiated via `for_each` over a map so that more log groups can be added by editing `sg.tfvars` alone.
- **Omitted computed attributes.** The discovery data includes `creation_time`, `stored_bytes`, `metric_filter_count`, `arn`, and `log_group_class` output. Only configurable inputs (`name`, `log_group_class`, `retention_in_days`) are modeled. Computed values are not declared in code.
- **Retention.** Discovery shows `retention_in_days: null` (never expire); the code matches this by leaving `retention_in_days` unset.
- **KMS.** Discovery shows `kms_key_id: null`; the code does not set `kms_key_id`, so the log group is not encrypted with a customer-managed key.
- **Tags.** Discovery shows no tags; the code sets no tags and has no `tags` variable.
- **Integration metadata.** Discovery records `integrations: /integrations/aws-qa-2`. This is inventory metadata only and does not appear in the code. The name suggests a QA environment, so check this before reusing the code for production.
- **Empty outputs.** `outputs.tf` is empty; the module's `name` output is not re-exported by the root.
- **Provider version.** `versions.tf` sets no version constraint; the pin lives in `.terraform.lock.hcl`. Consider adding a constraint.
