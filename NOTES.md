# AWS & DevOps Revision Notes

## Setup
> Values like `<ACCOUNT_ID>`, `<ADMIN_USER>` and `<LOG_BUCKET>` are placeholders – real account identifiers are kept out of this public repo.

- **AWS CLI** installed via Homebrew, signed in as IAM user `<ADMIN_USER>` (account `<ACCOUNT_ID>`, region `eu-west-2` London) with access keys in `~/.aws/credentials`.
- **Secret protection:** `git-secrets` blocks commits containing AWS keys; a global gitignore and this repo's `.gitignore` keep credential files out of Git.
- **GitHub:** `ross-stewart-dev`; this repo is public, with commits signed using the GitHub no-reply email.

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

## Lesson 3 – Git team workflow ✅
**The flow – "switch → box it → seal it → send it → PR":**
`git switch -c` → `git add` → `git commit` → `git push` → `gh pr create` → review → merge

**Key ideas**
- Everything in DevOps lives in Git (code, infrastructure, policies, pipelines): history, review, rollback, automation.
- `git status` – what's changed. *Untracked* = Git can see it but has never saved it. *Staged* = in the box, ready to commit.
- `origin` = the GitHub copy. "Up to date with origin" only reflects the last time Git checked – `git fetch`/`git pull` to refresh.
- Name files in `git add` – avoid `git add .`, which is how secrets get committed.
- **Conventional Commits:** `feat:` new work · `fix:` bug fix · `docs:` documentation · `chore:` housekeeping.
- **Commit hash** = a fingerprint of the commit's content, author and parent. Change any of those → new hash.
- **Git identity:** set `user.name` and `user.email`; use the GitHub **no-reply** email so your real address isn't public.
- `git diff` – review exactly what changed (`-` removed, `+` added) before committing. Never commit what you haven't read.
- **Merge methods:** merge commit (keeps every commit + a merge commit) · **squash** (one PR = one commit – easy to read and revert, most common) · rebase (replays commits in a straight line).
- **Rebase rewrites hashes** → never rebase a branch others have pulled. *(Revisit hands-on later.)*
- **Rewriting history** (`git filter-repo`, `--amend`, `reset --hard`) is only safe on commits nobody else has. Back up first. GitHub keeps PR commits forever, so cleaning history can mean recreating the repo.
- **Branch protection ruleset** on `main`: PR required, no force pushes, no deletion. Tested – a direct push was rejected with `GH013`.
- Private repos on GitHub Free can't use rulesets – they need a public repo or GitHub Pro.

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
git status                                           # what's changed
git switch -c <branch> / git branch -m <new-name>    # create / rename a branch
git add <file> / git commit -m "type: message"       # stage / commit
git push -u origin <branch>                          # send a new branch to GitHub
git diff                                             # review changes before committing
git log -1 --format='%h %ae | %s'                    # check the latest commit
git reset --hard origin/main                         # make local main match GitHub (destroys local changes!)
gh pr create / gh pr merge <n> --squash --delete-branch
```
