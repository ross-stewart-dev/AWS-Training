# VPC and web server

A reusable Terraform configuration for a custom VPC with public and private subnets in `eu-west-2`, and an nginx web server in the public subnet that only accepts HTTP from a single, caller-supplied IP address.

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
   │
 [ web-server ]  nginx on port 80
 security group: HTTP from <MY_IP>/32 only
```

| Resource | Purpose |
|---|---|
| `aws_vpc.main` | VPC with DNS support and hostnames enabled |
| `aws_internet_gateway.main` | Internet access for the public subnet |
| `aws_subnet.public` / `aws_subnet.private` | One subnet each in `eu-west-2a` |
| `aws_route_table.public` + association | Default route to the Internet Gateway |
| `aws_route_table.private` + association | Local route only – no path to or from the internet |
| `aws_security_group.web` | Security group for the web server |
| `aws_vpc_security_group_ingress_rule.http_from_me` | TCP 80 from a single `/32` |
| `aws_vpc_security_group_egress_rule.http_out` / `https_out` | Outbound TCP 80 and 443 only, for package installation |
| `aws_instance.web` | `t4g.nano` Ubuntu 24.04 (arm64), public IP, IMDSv2 required, encrypted root volume, nginx installed via `user_data` |

## Design decisions

- **Main route table left private.** Both subnets have explicit route table associations, so any subnet added later without one defaults to private.
- **No automatic public IPs.** `map_public_ip_on_launch` is off; the web server requests its public IP explicitly.
- **Least-privilege ingress.** HTTP is allowed from one `/32` only. The address is a required input with no default, so no personal value is stored in the code and the template cannot run without one.
- **Separate security group rule resources** rather than inline rules, so each rule is planned, reviewed and changed independently.
- **Restricted egress.** Outbound traffic is limited to TCP 80 and 443 for package installation. The destination cannot be narrowed to fixed addresses because package mirrors change; the scanner suppression for this rule is scoped to these two rules and carries a written justification.
- **IMDSv2 required** and the root volume encrypted.
- **Validated inputs.** `vpc_cidr` and `my_ip_cidr` are checked before any resources are created.

## Usage

```bash
cp terraform.tfvars.example terraform.tfvars   # set my_ip_cidr to your public IP /32
terraform init
terraform validate
terraform plan -out=tfplan
terraform apply tfplan
terraform output web_url

terraform plan -destroy -out=tfplan
terraform apply tfplan
```

## Verification

- Invalid CIDR input rejected by variable validation before planning.
- Subnets, CIDRs and route table associations confirmed with the AWS CLI and the VPC resource map.
- Web server returned `HTTP 200` from nginx at the `web_url` output, from the allowed IP.
- **Security group tested by removal:** replacing the allowed IP with a different address produced an in-place update of the single rule only, and connections then timed out.
- **Security scanning in CI:** Trivy reports no findings; a deliberately unencrypted root volume was blocked by the pipeline.
- After `destroy`, each resource was confirmed deleted with the EC2 `describe-*` APIs.

## Notable findings

- **Tag-based cleanup check reported deleted resources.** After `destroy`, the Resource Groups Tagging API still listed the terminated instance and deleted subnet. Querying EC2 directly confirmed they were gone; the tagging index updates asynchronously, so teardown is now verified against the service APIs.

## Known limitations

- Subnet ranges are not validated against the VPC range. With a different `vpc_cidr`, `plan` succeeds but `apply` would fail partway through. Planned fix: derive subnet ranges from `vpc_cidr` using `cidrsubnet()`.
- HTTP only; no TLS.
- VPC Flow Logs not yet enabled (tracked in issue #15). The scanner finding is suppressed with an expiry date, so it resurfaces automatically if not completed.
