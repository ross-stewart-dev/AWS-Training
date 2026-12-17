# Python tooling

Read-only boto3 scripts for auditing an AWS account. Both use only `Describe*` calls, so they can run with a read-only IAM role.

## How the audits work

```mermaid
flowchart LR
    scripts["audit_subnets.py<br/>tag_audit.py"] -->|"Describe* calls only<br/>read-only"| api[EC2 API]
    api --> data["subnets · route tables<br/>VPCs · security groups"]
    data --> rules{"rules<br/>0.0.0.0/0 route to igw-?<br/>required tags present?"}
    rules --> report["report<br/>PUBLIC / private<br/>missing tags"]
```

## Setup

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
```

Scripts use the standard AWS credential chain and region configuration. Runtime dependencies are pinned in `requirements.txt`; development tools in `requirements-dev.txt`.

Code is linted and formatted with [ruff](https://docs.astral.sh/ruff/), enforced on every pull request:

```bash
pip install -r requirements-dev.txt
ruff check .
ruff format --check .
```

---

## Subnet exposure audit – `audit_subnets.py`

Lists every subnet in the current region and classifies each one as public or private by inspecting the route table it actually uses.

### How it works

1. Fetches all subnets and all route tables in two API calls.
2. Resolves each subnet's effective route table: its explicit association if one exists, otherwise its VPC's main route table.
3. Classifies the subnet as **public** only if that route table has a `0.0.0.0/0` route whose target is an Internet Gateway (`igw-`). A default route to a NAT Gateway is correctly treated as private.

### Design decisions

- **Effective route table, not just explicit associations.** Subnets without an explicit association inherit the main route table – a common blind spot, and the reason the default VPC is public everywhere.
- **Classification by route target.** Checking only for a `0.0.0.0/0` route would misreport private subnets that reach the internet through a NAT Gateway.

### Example output

```
vpc-<id> subnet-<id> 10.50.10.0/24 eu-west-2a PUBLIC
vpc-<id> subnet-<id> 10.50.20.0/24 eu-west-2a private
vpc-<id> subnet-<id> 172.31.0.0/20 eu-west-2c PUBLIC
```

### Verification

Tested against a VPC with known answers (the [VPC web server network](../terraform/vpc-web-server)) alongside the default VPC, covering all three cases:

| Case | Expected | Result |
|---|---|---|
| Explicit association, route to Internet Gateway | public | public |
| Explicit association, local route only | private | private |
| No explicit association, inherits main route table with Internet Gateway route | public | public |

---

## Tag compliance audit – `tag_audit.py`

Reports VPCs, subnets and security groups that are missing any required tag (`Name`, `Project`).

### Design decisions

- **One check, many resource types.** A single `missing_tags()` function is applied to every resource type, so the rule is defined once and adding a resource type takes a few lines.
- **Untagged resources handled explicitly.** AWS omits the `Tags` field entirely on resources with no tags; the check treats that as an empty tag set rather than failing.
- **Required tags in one place** (`REQUIRED_TAGS`), so the policy can change without touching the logic.

### Example output

```
VPC vpc-<id> is missing ['Name', 'Project']
Subnet subnet-<id> is missing ['Name', 'Project']
SecurityGroup sg-<id> is missing ['Name', 'Project']
```

### Verification

Run against an account containing the AWS-created default VPC: it reported the VPC, all four default subnets and the default security group as untagged, as expected for resources AWS creates without tags.

---

## Known limitations

- Single region per run.
- No pagination: accounts with very large numbers of resources would need paginated API calls.
- Plain-text output only; no JSON or CSV export, and no non-zero exit code for use as a CI check.
