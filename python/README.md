# Subnet exposure audit

Python (boto3) script that lists every subnet in the current AWS region and classifies each one as public or private by inspecting the route table it actually uses.

## How it works

1. Fetches all subnets and all route tables in two API calls.
2. Resolves each subnet's effective route table: its explicit association if one exists, otherwise its VPC's main route table.
3. Classifies the subnet as **public** only if that route table has a `0.0.0.0/0` route whose target is an Internet Gateway (`igw-`). A default route to a NAT Gateway is correctly treated as private.

## Design decisions

- **Effective route table, not just explicit associations.** Subnets without an explicit association inherit the main route table – a common blind spot, and the reason the default VPC is public everywhere.
- **Classification by route target.** Checking only for a `0.0.0.0/0` route would misreport private subnets that reach the internet through a NAT Gateway.
- **Read-only.** Uses only `Describe*` calls, so it can run with a read-only IAM role.
- **Pinned dependencies** in `requirements.txt`.

## Usage

```bash
python3 -m venv .venv
source .venv/bin/activate
pip install -r requirements.txt
python audit_subnets.py
```

Uses the standard AWS credential chain and region configuration.

Example output:

```
vpc-<id> subnet-<id> 10.50.10.0/24 eu-west-2a PUBLIC
vpc-<id> subnet-<id> 10.50.20.0/24 eu-west-2a private
vpc-<id> subnet-<id> 172.31.0.0/20 eu-west-2c PUBLIC
```

## Verification

Tested against a VPC with known answers (the [T3 network](../terraform/t3-vpc-web-server)) alongside the default VPC, covering all three cases:

| Case | Expected | Result |
|---|---|---|
| Explicit association, route to Internet Gateway | public | public |
| Explicit association, local route only | private | private |
| No explicit association, inherits main route table with Internet Gateway route | public | public |

## Known limitations

- Single region per run.
- No pagination: accounts with very large numbers of subnets or route tables would need paginated API calls.
- Plain-text output; no JSON or CSV export yet.
