"""Report VPCs, subnets and security groups that
are missing required tags."""

import boto3

REQUIRED_TAGS = ["Name", "Project"]


def missing_tags(resource):
    tag_names = []
    for tag in resource.get("Tags", []):
        tag_names.append(tag["Key"])

    missing = []
    for required in REQUIRED_TAGS:
        if required not in tag_names:
            missing.append(required)
    return missing


ec2 = boto3.client("ec2")
vpcs = ec2.describe_vpcs()["Vpcs"]

for vpc in vpcs:
    missing = missing_tags(vpc)
    if missing:
        print("VPC", vpc["VpcId"], "is missing", missing)

subnets = ec2.describe_subnets()["Subnets"]

for subnet in subnets:
    missing = missing_tags(subnet)
    if missing:
        print("Subnet", subnet["SubnetId"], "is missing", missing)

securitygroups = ec2.describe_security_groups()["SecurityGroups"]

for securitygroup in securitygroups:
    missing = missing_tags(securitygroup)
    if missing:
        print("SecurityGroup", securitygroup["GroupId"], "is missing", missing)
