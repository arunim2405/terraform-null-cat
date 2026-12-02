# zz-kyro-drift-s3

Manual-test fixture for Kyro "Fix a drift" on QA (demo-org, workflow `zz-kyro-drift/zz-kyro-drift-s3`).
One private, empty, encrypted S3 bucket with versioning on. Out-of-band change: run
`zz-kyro-drift-aws-mutator` with `TF_VAR_drift_case=s3_manual` (changes the Environment/Owner tags,
adds a ChangedBy tag, suspends versioning). Then run a drift check on `zz-kyro-drift-s3`.
