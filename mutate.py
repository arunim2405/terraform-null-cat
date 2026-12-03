"""Out-of-band tag change on a fixture bucket: mutate.py <bucket> manual|restore <value>."""
import sys

import boto3

bucket, case, value = sys.argv[1:4]
s3 = boto3.client("s3", region_name="eu-central-1")
tags = {t["Key"]: t["Value"] for t in s3.get_bucket_tagging(Bucket=bucket).get("TagSet", [])}
print("before", bucket, tags)
for k in ("Owner", "ChangedBy"):
    tags.pop(k, None)
if case == "manual":
    tags.update({"Environment": "prod", "Owner": "console-user", "ChangedBy": value})
else:
    tags["Environment"] = "demo"
s3.put_bucket_tagging(Bucket=bucket, Tagging={"TagSet": [{"Key": k, "Value": v} for k, v in tags.items()]})
print("after", bucket, tags)
