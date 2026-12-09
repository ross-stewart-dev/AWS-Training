# T2 – First Terraform server

A single EC2 instance in `eu-west-2`, defined in Terraform.

## What it builds

| Resource | Details |
|---|---|
| `aws_instance.first` | `t4g.nano` (Graviton/arm64), Ubuntu 24.04, no public IP, IMDSv2 required |

Data sources (read only):
- `data.aws_ami.ubuntu` – latest official Ubuntu 24.04 arm64 image, filtered by Canonical's owner ID, so no AMI ID is hardcoded.
- `data.aws_subnet.default` – the default subnet in `eu-west-2a`.

All resources receive `Project`, `ManagedBy` and `Lesson` tags via the provider's `default_tags`.

## Usage

```bash
terraform init
terraform plan -out=tfplan
terraform apply tfplan

terraform plan -destroy -out=tfplan
terraform apply tfplan
```

## Verification

- Re-running `plan` after `apply` reported no changes.
- **Drift detection:** a tag changed outside Terraform was detected by `plan` and reverted by `apply`.
- After `destroy`, a tag-based query confirmed nothing tagged `Project=aws-training` was running.

## Problems found and fixed

- **Unexpected public IP.** `associate_public_ip_address = false` was ignored and the instance received a public IP. Checking the real state with the AWS CLI showed the default subnet's auto-assign setting was taking precedence because no `subnet_id` was set. Fixed by adding an explicit subnet, then verified the public IP was gone.
- **Region typo caught in review.** The plan showed resources in `us-west-2` instead of `eu-west-2`; corrected before anything was created.
- **Wrong resource edited during drift testing.** A console tag change landed on a terminated instance with the same Name tag. Resources are now identified by ID, not name.
