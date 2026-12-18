"""Out-of-band changes to zz-kyro-drift-aws (the runner has boto3, not the aws CLI).
mutate.py <case> <value> <region> <port>"""
import sys

import boto3

case, value, region, port = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
ssm = boto3.client("ssm", region_name=region)
ec2 = boto3.client("ec2", region_name=region)


def put(name, description):
    """Change a parameter's description (its value is sensitive in the provider, so a plan would hide it)."""
    value = ssm.get_parameter(Name=name)["Parameter"]["Value"]
    ssm.put_parameter(Name=name, Value=value, Description=description, Type="String", Overwrite=True)
    print("put", name, "description", description)


def perm(cidr):
    return [{"IpProtocol": "tcp", "FromPort": port, "ToPort": port, "IpRanges": [{"CidrIp": cidr}]}]


def sg_id():
    groups = ec2.describe_security_groups(Filters=[{"Name": "group-name", "Values": ["zz-kyro-drift-sg"]}])["SecurityGroups"]
    assert len(groups) == 1, groups
    return groups[0]["GroupId"]


def swap(old, new):
    gid = sg_id()
    try:
        ec2.revoke_security_group_ingress(GroupId=gid, IpPermissions=perm(old))
        print("revoked", gid, old)
    except Exception as exc:  # noqa: BLE001 - absent rule is fine
        print("revoke skipped", gid, old, type(exc).__name__)
    try:
        ec2.authorize_security_group_ingress(GroupId=gid, IpPermissions=perm(new))
        print("authorized", gid, new)
    except Exception as exc:  # noqa: BLE001 - a duplicate rule is fine
        print("authorize skipped", gid, new, type(exc).__name__)


if case == "probe":
    print("caller", boto3.client("sts", region_name=region).get_caller_identity()["Arn"])
if case in ("params", "param_tfvars"):
    put("/zz-kyro-drift/tfvars-param", f"tfvars-{value}")
if case in ("params", "param_module"):
    put("/zz-kyro-drift/module-param", f"module-{value}")
if case == "sg_open":
    swap("10.0.0.0/16", "0.0.0.0/0")
if case == "sg_close":
    swap("0.0.0.0/0", "10.0.0.0/16")
if case in ("s3_unblock", "s3_block"):
    # re-test item 3: one block_public_* flag off on the empty fixture bucket (no policy, ACLs disabled)
    s3 = boto3.client("s3", region_name=region)
    off = case == "s3_unblock"
    s3.put_public_access_block(Bucket="zz-kyro-drift-756925330322-euc1", PublicAccessBlockConfiguration={
        "BlockPublicAcls": True, "IgnorePublicAcls": True, "BlockPublicPolicy": not off, "RestrictPublicBuckets": True})
    print("put public access block", "BlockPublicPolicy", not off)
if case == "param_tofu":
    put("/zz-kyro-drift/tofu-param", f"tofu-{value}")
S3_FIXTURES = {"s3": "zz-kyro-drift-s3", "s3demo": "zz-kyro-demo-s3", "s3fresh": "zz-kyro-drift-fresh", "s3user": "zz-kyro-user-s3"}
s3_fixture, _, s3_action = case.rpartition("_")
if s3_fixture in S3_FIXTURES and s3_action in ("manual", "restore"):
    # manual-test fixtures: tags + versioning only (the bucket stays private)
    s3 = boto3.client("s3", region_name=region)
    fixture = S3_FIXTURES[s3_fixture]
    bucket = f"{fixture}-756925330322-euc1"
    tags = {"Fixture": fixture, "ManagedBy": "stackguardian", "Environment": "qa", "Owner": "platform-team"}
    if s3_action == "manual":
        tags.update({"Environment": "prod", "Owner": "console-user", "ChangedBy": value})
    s3.put_bucket_tagging(Bucket=bucket, Tagging={"TagSet": [{"Key": k, "Value": v} for k, v in tags.items()]})
    status = "Suspended" if s3_action == "manual" else "Enabled"
    s3.put_bucket_versioning(Bucket=bucket, VersioningConfiguration={"Status": status})
    print("s3", bucket, "tags", tags, "versioning", status)
if case in ("s3var_manual", "s3var_restore"):
    # F-var: only the two tags whose values come from terraform.tfvars and a variable default
    s3 = boto3.client("s3", region_name=region)
    bucket = "zz-kyro-parity-var-756925330322-euc1"
    manual = case == "s3var_manual"
    tags = {"Fixture": "zz-kyro-parity-var", "ManagedBy": "stackguardian",
            "Environment": "prod" if manual else "qa", "Owner": "console-user" if manual else "platform-team"}
    s3.put_bucket_tagging(Bucket=bucket, Tagging={"TagSet": [{"Key": k, "Value": v} for k, v in tags.items()]})
    print("s3", bucket, "tags", tags)
if case in ("s3set_manual", "s3set_restore"):
    # F-set: Environment comes from IaC input data, Owner from the TF_VAR_owner environment variable
    s3 = boto3.client("s3", region_name=region)
    bucket = "zz-kyro-ccp-set-756925330322-euc1"
    manual = case == "s3set_manual"
    tags = {"Fixture": "zz-kyro-ccp-set", "ManagedBy": "stackguardian",
            "Environment": "prod" if manual else "qa", "Owner": "console-user" if manual else "platform-team"}
    s3.put_bucket_tagging(Bucket=bucket, Tagging={"TagSet": [{"Key": k, "Value": v} for k, v in tags.items()]})
    print("s3", bucket, "tags", tags)
