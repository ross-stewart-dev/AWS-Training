# T3 – VPC network

A reusable Terraform configuration for a custom VPC with public and private subnets in `eu-west-2`. Region, availability zone and address ranges are input variables, so the same code can build other environments.

## Architecture

```
                  Internet
                     │
              [ Internet Gateway ]
                     │
   ┌──────────── VPC 10.50.0.0/16 ────────────┐
   │                                           │
 Public subnet 10.50.10.0/24         Private subnet 10.50.20.0/24
 route table:                        route table:
   10.50.0.0/16 → local                10.50.0.0/16 → local
   0.0.0.0/0    → Internet Gateway
```

| Resource | Purpose |
|---|---|
| `aws_vpc.main` | VPC with DNS support and hostnames enabled |
| `aws_internet_gateway.main` | Internet access for the public subnet |
| `aws_subnet.public` / `aws_subnet.private` | One subnet each in `eu-west-2a` |
| `aws_route_table.public` + association | Default route to the Internet Gateway |
| `aws_route_table.private` + association | Local route only – no path to or from the internet |

## Design decisions

- **Main route table left private.** Both subnets have explicit route table associations, so any subnet added later without one defaults to private.
- **No automatic public IPs.** `map_public_ip_on_launch` is off; instances get a public IP only when explicitly requested.
- **Validated inputs.** `vpc_cidr` is checked before any resources are created.
- **Outputs** expose the VPC and subnet IDs for use by other configurations and scripts.

## Usage

```bash
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output

terraform plan -destroy -out=tfplan
terraform apply tfplan
```

## Verification

- Invalid input (`vpc_cidr=banana`) rejected by the validation rule before planning.
- Re-running `plan` after `apply` reported no changes.
- Subnets, CIDRs and route table associations confirmed with the AWS CLI and the VPC resource map.
- After `destroy`, a tag-based query confirmed no `Lesson=t3` resources remained.

## Problems found and fixed

- **Built manually first.** The network was first created and torn down with individual AWS CLI commands to understand each dependency. This required manual ID tracking and teardown ordering, and exposed a non-idempotent step that failed on re-run – the issues Terraform's state and dependency graph address.
- **Caught before deployment by `terraform validate`:** a validation block outside its variable, `cidrsubnet` used in place of `cidrhost` (which would have rejected every input), and a route table association referencing an undeclared route table.

## Known limitation

Subnet ranges are not validated against the VPC range. With a different `vpc_cidr`, `plan` succeeds but `apply` would fail partway through. Planned fix: derive subnet ranges from `vpc_cidr` using `cidrsubnet()`.

## Roadmap

- Security group and web server in the public subnet
- Python (boto3) script that classifies subnets as public or private from their route tables
