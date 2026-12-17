# EC2 baseline

A hardened baseline EC2 instance in `eu-west-2`: private, encrypted and metadata-protected by default.

## Architecture

```mermaid
flowchart TB
    ami[("Ubuntu 24.04 arm64 AMI<br/>Canonical owner ID")]

    subgraph vpc["Default VPC"]
        subgraph subnet["Default subnet eu-west-2a"]
            ec2["ec2-baseline<br/>t4g.nano · IMDSv2 required<br/>encrypted root volume · no public IP"]
        end
    end

    ami -.->|data source lookup| ec2
```

### Resources

| Resource | Details |
|---|---|
| `aws_instance.baseline` | `t4g.nano` (Graviton/arm64), Ubuntu 24.04, no public IP, IMDSv2 required, encrypted root volume |

Data sources (read only):
- `data.aws_ami.ubuntu` – latest official Ubuntu 24.04 arm64 image, restricted to Canonical's owner ID.
- `data.aws_subnet.default` – the default subnet in `eu-west-2a`.

All resources receive `Project`, `Environment` and `ManagedBy` tags via the provider's `default_tags`.

## Usage

```bash
terraform init
terraform plan -out=tfplan
terraform apply tfplan

terraform plan -destroy -out=tfplan
terraform apply tfplan
```

## Verification

- **Drift detection:** a tag changed outside Terraform was detected by `plan` and reverted by `apply`.
- After `destroy`, a tag-based query confirmed nothing tagged `Project=ec2-baseline` was running.

## Notable findings

- **Unexpected public IP.** `associate_public_ip_address = false` was ignored and the instance received a public IP. Checking the real state with the AWS CLI showed the default subnet's auto-assign setting was taking precedence because no `subnet_id` was set. Fixed by adding an explicit subnet, then verified the public IP was gone.
