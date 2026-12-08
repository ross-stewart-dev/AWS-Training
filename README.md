# AWS & DevOps Training

A hands-on AWS and DevOps portfolio. Everything here was built, tested and torn down on a real AWS account – with cost, security and team workflow treated as first-class concerns, the way they are in production.

## Projects

| Project | What it shows |
|---|---|
| [`terraform/t2-first-server`](terraform/t2-first-server) | First Terraform configuration: an EC2 server with a data-source AMI lookup, IMDSv2, default tagging, saved plans, drift detection and verified teardown |
| [`cloudtrail`](cloudtrail) | S3 bucket policy for CloudTrail audit logging, protected against the confused deputy problem with `aws:SourceArn` |

More projects are added as the training progresses (see [Roadmap](#roadmap)).

## Practices used throughout

- **Infrastructure as Code** – infrastructure is defined in Terraform, reviewed as a plan, and applied from a saved plan file so what was reviewed is exactly what gets built.
- **Cost control** – no free tier: every resource is built, verified and destroyed in the same session; small Graviton instances; a monthly AWS budget with alerts at 50% and 100%; all resources tagged so anything left running can be found by tag.
- **Security by default** – IMDSv2 enforced on EC2, S3 Block Public Access at account level, least-privilege resource policies, no public IPs unless needed.
- **No secrets in Git** – `git-secrets` pre-commit scanning, a `.gitignore` covering credentials, Terraform state and plan files, and placeholders instead of account identifiers.
- **Team Git workflow** – every change goes through a branch and pull request; `main` is protected by a ruleset (PR required, no force pushes, no deletion); squash merges and [Conventional Commits](https://www.conventionalcommits.org/).
- **Verify, don't assume** – every change is checked against the real AWS state with the CLI or console.

## Repository layout

```
.
├── cloudtrail/              # CloudTrail S3 bucket policy (template)
├── terraform/
│   └── t2-first-server/     # First Terraform project
├── NOTES.md                 # Revision notes for each lesson
└── README.md
```

## Tools

AWS (EC2, S3, IAM, CloudTrail, Budgets) · Terraform · AWS CLI · Git & GitHub CLI · VS Code

## Roadmap

- [x] AWS account baseline: MFA, budgets, audit logging
- [x] Git team workflow and branch protection
- [x] Terraform fundamentals: init, plan, apply, drift, destroy
- [ ] Networking: VPCs, subnets, routing, security groups
- [ ] Terraform: load-balanced clusters, remote state, modules, secrets, testing
- [ ] CI/CD: GitHub Actions with OIDC (no stored AWS keys)
- [ ] Containers: Docker, ECS, Kubernetes
- [ ] Observability, security scanning and reliability

## Note on identifiers

Values such as `<ACCOUNT_ID>` are placeholders – real account identifiers are deliberately kept out of this public repository.
