# CloudTrail audit logging

S3 bucket policy allowing a CloudTrail trail to deliver API audit logs to a dedicated, private S3 bucket.

## Architecture

```mermaid
flowchart LR
    api["AWS API calls<br/>console · CLI · SDK"] --> trail["CloudTrail trail<br/>log file validation"]
    trail -->|"s3:PutObject<br/>allowed only when aws:SourceArn = this trail"| bucket[("S3 bucket &lt;LOG_BUCKET&gt;<br/>Block Public Access")]
    other["Any other trail or account"] -.->|"no matching SourceArn: not allowed"| bucket
```

## Policy

[`bucket-policy.json`](bucket-policy.json) grants the CloudTrail service two permissions:

| Statement | Action | Resource |
|---|---|---|
| `AllowCloudTrailToCheckBucketPermissions` | `s3:GetBucketAcl` | The log bucket |
| `AllowCloudTrailToWriteLogs` | `s3:PutObject` | The account's log prefix only (`AWSLogs/<ACCOUNT_ID>/*`) |

Both statements are restricted by an `aws:SourceArn` condition to a single named trail. Without it, any CloudTrail trail – including one in another AWS account – could write to the bucket (the confused deputy problem). Writes also require `bucket-owner-full-control`, so the bucket owner always owns the log files.

`<LOG_BUCKET>` and `<ACCOUNT_ID>` are placeholders.

## Deployment

1. Created the S3 bucket in `eu-west-2`, with Block Public Access enabled at both bucket and account level.
2. Attached the policy with `aws s3api put-bucket-policy`.
3. Created a trail with log file validation enabled, then started logging.

## Verification

- `get-trail-status` confirmed the trail was logging.
- Delivered `.json.gz` log files were listed and inspected, confirming API calls were recorded with caller identity and source IP.
- Torn down in dependency order: trail, then bucket contents, then bucket.
