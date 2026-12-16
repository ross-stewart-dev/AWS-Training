# AWS Platform Engineering

AWS and DevOps projects built, tested and torn down on a live AWS account, with security, cost control and team workflow applied throughout.

## Projects

| Project | What it shows |
|---|---|
| [`python`](python) | Python (boto3) audits: subnet exposure (public vs private from the effective route table) and tag compliance |
| [`terraform/vpc-web-server`](terraform/vpc-web-server) | Reusable VPC with public and private subnets and an nginx web server locked to a single IP by a least-privilege security group |
| [`terraform/ec2-baseline`](terraform/ec2-baseline) | Hardened EC2 instance: IMDSv2, encrypted root volume, no public IP, saved plans and drift detection |
| [`cloudtrail`](cloudtrail) | S3 bucket policy for CloudTrail logging, scoped with `aws:SourceArn` to prevent confused deputy access |

## Practices used throughout

- **Infrastructure as Code** – Terraform with reviewed, saved plans: what is reviewed is exactly what is applied.
- **Security by default** – IMDSv2, encrypted storage, account-level S3 Block Public Access, least-privilege policies, private-by-default networking.
- **Cost control** – AWS Budgets alerting, consistent tagging, and every environment destroyed after testing.
- **No secrets in Git** – `git-secrets` pre-commit scanning, state and plan files ignored, placeholders for account identifiers.
- **Continuous integration** – every pull request runs automated checks in GitHub Actions: Terraform formatting, validation and Trivy security scanning, and Python linting and formatting with ruff. Changes cannot merge into `main` unless they pass.
- **Team workflow** – branch and pull request for every change, protected `main`, squash merges, [Conventional Commits](https://www.conventionalcommits.org/).
- **Verification** – every change confirmed against live AWS state, and every pipeline check proven with a negative test that it blocks bad changes.

## Repository layout

```
.
├── .github/workflows/       # CI: Terraform and Python checks
├── cloudtrail/              # CloudTrail S3 bucket policy
├── python/                  # Python (boto3) tooling
├── terraform/
│   ├── ec2-baseline/        # Hardened EC2 instance
│   └── vpc-web-server/      # Custom VPC and web server
└── README.md
```

## Tools

AWS (EC2, VPC, S3, IAM, CloudTrail, Budgets) · Terraform · Python (boto3, ruff) · GitHub Actions · Trivy · AWS CLI · Git & GitHub CLI · VS Code

## Roadmap

- [x] AWS account baseline: MFA, budgets, audit logging
- [x] Git team workflow and branch protection
- [x] Terraform fundamentals: init, plan, apply, drift, destroy
- [x] Networking: VPCs, subnets, routing, security groups
- [ ] Terraform: load-balanced clusters, remote state, modules, secrets, testing
- [ ] CI/CD: GitHub Actions with OIDC (no stored AWS keys)
- [ ] Containers: Docker, ECS, Kubernetes
- [ ] Observability and reliability

## Note on identifiers

Values such as `<ACCOUNT_ID>` are placeholders – real account identifiers are deliberately kept out of this public repository.
