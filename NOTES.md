# AWS & DevOps Revision Notes

## Setup
- **AWS CLI** installed via Homebrew, signed in as IAM user `<ADMIN_USER>` (account `<ACCOUNT_ID>`, region `eu-west-2` London) with access keys in `~/.aws/credentials`.
- **Secret protection:** `git-secrets` blocks commits containing AWS keys; a global gitignore and this repo's `.gitignore` keep credential files out of Git.
- **GitHub:** logged in as `ross-stewart-dev`; this repo is private.

---

## Lesson 1 – Account baseline ✅
| Check | Result |
|---|---|
| Root MFA | On |
| Root access keys | None (root should never have keys) |
| `<ADMIN_USER>` MFA | On |
| Admin rights | Via the `Admins` group, not attached to the user directly |
| Budget `monthly-10gbp` | Alerts at **50%** actual, 100% actual, 100% forecast |

**Key ideas**
- **ARN** = AWS's unique ID for anything: `arn:aws:iam::<ACCOUNT_ID>:user/<ADMIN_USER>`
- **Root user** = the account's email login. Unlimited power, no permission policy can restrict it → MFA, no keys, lock it away.
- Grant permissions to **groups**, not individual users.

---

## Lesson 2 – Audit logging with CloudTrail ✅
- **Event history** – free, last 90 days, one region at a time. Console: CloudTrail → Event history.
- **Trail** – copies logs to S3 so they're kept as long as you choose. Built, tested and deleted (cost ~1p).
- **Account-level S3 Block Public Access** – turned ON permanently. The most restrictive setting always wins.

**Key ideas**
- **Everything is an API call** – console clicks too – and CloudTrail records them, with the source IP.
- **`--query`** filters output on your Mac: `Events[0]` = first item, `Events[]` = every item. For `lookup-events`, first = newest. Check the sort order per command.
- **`--max-results`** filters on AWS's side (server-side), **`--query`** on yours (client-side). Filter server-side when you can.
- **Policy parts:** Effect (allow/deny) · Principal (who) · Action (what) · Resource (which thing) · Condition (only if).
- **Confused deputy:** granting a *service* access needs an `aws:SourceArn` / `aws:SourceAccount` condition, or other accounts can use that service against your resource. AWS fills these values in, so callers can't fake them.
- **Created ≠ working:** a new trail doesn't log until `start-logging`.
- **Console vs CLI disagree?** Refresh the console – the CLI asks AWS directly.
- **Teardown order:** delete the trail → empty the bucket → delete the bucket.

---

## Lesson 3 – Git team workflow (in progress)
- Companies never push straight to `main`: **branch → commit → push → pull request → review → merge**.
- `git status` – what's changed. *Untracked* = Git can see the file but has never saved it.
- `origin` = the GitHub copy of the repo.
- `git switch -c <name>` – create a branch and move onto it. Prefixes: `feature/`, `fix/`, `docs/`.

---

## Commands so far
```
aws sts get-caller-identity                          # who am I?
aws iam get-account-summary --query '...'            # root MFA / root keys
aws budgets describe-notifications-for-budget ...    # budget alerts
aws cloudtrail lookup-events --max-results N ...     # recent activity
aws s3api create-bucket / delete-bucket              # buckets
aws s3api get-public-access-block --bucket X         # bucket privacy
aws s3control get/put-public-access-block            # account-wide privacy
aws s3api put-bucket-policy --policy file://...      # attach a policy
aws cloudtrail create-trail / start-logging / get-trail-status / delete-trail
aws s3 ls s3://bucket --recursive                    # list files
aws s3 rm s3://bucket --recursive                    # delete files
git status / git switch -c <branch>
```

## Open items
- Confirm the root email for account <ACCOUNT_ID>; check other email addresses for other AWS accounts that may be costing money.
- No IAM password policy set yet.
