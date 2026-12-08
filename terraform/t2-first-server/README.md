# T2 – First Terraform server

A single EC2 server in `eu-west-2` (London), defined in Terraform.

## What it builds

| Resource | Details |
|---|---|
| `aws_instance.first` | `t4g.nano` (Graviton/arm64), Ubuntu 24.04, no public IP, IMDSv2 required |

It also **reads** (doesn't create):
- `data.aws_ami.ubuntu` – the newest official Ubuntu 24.04 arm64 image, filtered by Canonical's owner ID, so no AMI ID is hardcoded and it works in any region.
- `data.aws_subnet.default` – the default subnet in `eu-west-2a`.

All resources get `Project`, `ManagedBy` and `Lesson` tags automatically via the provider's `default_tags`.

## Cost

About **£0.004/hour** while running. Built, tested and destroyed in one session – total cost under 1p.

## How to run

```bash
terraform init                       # download the AWS provider
terraform plan -out=tfplan           # review the changes and save the plan
terraform apply tfplan               # apply exactly what was reviewed
terraform plan -destroy -out=tfplan  # plan the teardown
terraform apply tfplan               # tear down
```

## What I tested

- **Idempotence** – running `plan` again after `apply` reported *No changes*.
- **Drift detection** – changed a tag outside Terraform; `plan` detected the difference and `apply` reverted it.
- **Teardown** – after destroying, confirmed with the AWS CLI that nothing tagged `Project=aws-training` was still running.

## What I learned

- **`associate_public_ip_address = false` was silently ignored.** The server still got a public IP, because without an explicit `subnet_id` the default subnet's auto-assign setting won. Fixed by setting `subnet_id`, then verified with the CLI that the public IP was gone. Lesson: check what was really built, not just what the code says.
- **Read the plan before applying.** A one-letter region typo (`us-west-2` instead of `eu-west-2`) showed up in the plan and was fixed before anything was created.
- **`forces replacement`** in a plan means delete-and-recreate – harmless here, but on a database it would mean data loss.
- **Identify resources by ID, not name.** A tag edit in the console landed on a terminated instance with the same Name tag.
