# zz-kyro-drift-fresh

Manual-test fixture for Kyro "Fix a drift" on QA (demo-org, workflow `zz-kyro-drift/zz-kyro-drift-fresh`).
One private, empty, encrypted S3 bucket with versioning on. Out-of-band change: run
`zz-kyro-drift-aws-mutator` with `TF_VAR_drift_case=s3fresh_manual` (`s3fresh_restore` undoes it) (changes the Environment/Owner tags,
adds a ChangedBy tag, suspends versioning). Then run a drift check on `zz-kyro-drift-fresh`.
