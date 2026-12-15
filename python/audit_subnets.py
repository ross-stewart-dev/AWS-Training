"""List every subnet in the current region and classify it as public or private
from its route table"""

import boto3


def is_public(route_table):
    for route in route_table["Routes"]:
        if route.get("DestinationCidrBlock") == "0.0.0.0/0" and route.get(
            "GatewayId", ""
        ).startswith("igw-"):
            return True
    return False


ec2 = boto3.client("ec2")
response = ec2.describe_subnets()
route_tables = ec2.describe_route_tables()["RouteTables"]

for subnet in response["Subnets"]:
    subnet_id = subnet["SubnetId"]
    table = None

    for rt in route_tables:
        for assoc in rt["Associations"]:
            if assoc.get("SubnetId") == subnet_id:
                table = rt

    if table is None:
        for rt in route_tables:
            if rt["VpcId"] == subnet["VpcId"]:
                for assoc in rt["Associations"]:
                    if assoc.get("Main"):
                        table = rt

    status = "PUBLIC" if is_public(table) else "private"
    print(
        subnet["VpcId"],
        subnet_id,
        subnet["CidrBlock"],
        subnet["AvailabilityZone"],
        status,
    )
