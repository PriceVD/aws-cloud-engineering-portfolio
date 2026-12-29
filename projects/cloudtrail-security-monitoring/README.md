# AWS CloudTrail and Security Monitoring

## Objective

Build a Terraform example for centralized AWS account activity logging and basic security-event alerting. It demonstrates how CloudTrail, Amazon S3, CloudWatch Logs, metric filters, CloudWatch alarms and Amazon SNS can work together to improve visibility into management-plane activity.

This is an infrastructure-as-code example for review and planning. It has **not been applied** and does not represent a deployed monitoring environment.

## Architecture

1. A multi-Region CloudTrail trail captures management events, including read and write activity, and global service events.
2. CloudTrail delivers log files to a dedicated S3 bucket.
3. The S3 bucket has public-access blocks, versioning, default SSE-S3 encryption and a policy that permits CloudTrail delivery while denying insecure transport.
4. CloudTrail also delivers events to a CloudWatch Logs group with a 90-day retention setting.
5. CloudWatch Logs metric filters identify selected security-relevant event patterns.
6. CloudWatch metric alarms publish state changes to an SNS topic.

## Security event patterns

| Signal | Example event pattern | Why it matters |
|---|---|---|
| Failed console logins | ConsoleLogin failure | May indicate password guessing or account access issues |
| Root account activity | Root identity | Root use should be rare and investigated |
| Unauthorized API calls | AccessDenied / UnauthorizedOperation | Can indicate probing, misconfiguration or insufficient permissions |
| IAM access and policy changes | Selected IAM key, login-profile and policy events | Changes can affect identity and privilege boundaries |
| Security group changes | Selected EC2 security-group rule events | Changes can unintentionally expose workloads |

These are baseline detections, not a complete threat-detection rule set. Event patterns should be tested against representative CloudTrail records and tuned to the account's operational context.

## Files

- main.tf: S3 log archive, bucket policy, CloudTrail, CloudWatch Logs, IAM delivery role, metric filters, alarms and SNS topic.
- variables.tf: configurable region, account ID, bucket, trail and log group names.
- versions.tf: Terraform and AWS provider requirements.
- outputs.tf: key resource identifiers.
- terraform.tfvars.example: illustrative inputs only.

## Validation and deployment boundary

The intended local review sequence is:

~~~powershell
terraform -chdir=projects/cloudtrail-security-monitoring fmt -check
terraform -chdir=projects/cloudtrail-security-monitoring init
terraform -chdir=projects/cloudtrail-security-monitoring validate
terraform -chdir=projects/cloudtrail-security-monitoring plan
~~~

The example values must be reviewed before any real deployment:

- Replace the example 12-digit account_id with the target AWS account ID.
- Replace bucket_name with a globally unique S3 bucket name.
- Confirm the target Region and naming conventions.
- Review IAM permissions and organizational policies.
- Confirm log retention, encryption and alert-routing requirements.
- Subscribe an approved security operations mailbox or incident workflow to the SNS topic outside this example, then confirm the subscription.

No terraform apply has been run. No AWS resources have been created by this project.

## Important design considerations and limitations

- The example uses SSE-S3 (AES256) for server-side encryption. Organizations requiring customer-managed key control, key rotation policies or centralized key administration should evaluate SSE-KMS and its additional key policy and permissions.
- S3 versioning helps recover from accidental object changes or deletion but is not a complete immutable archive. Consider S3 Object Lock, lifecycle policies, cross-account log archival and a dedicated log-archive account for stronger protection.
- The SNS topic has no subscriptions in this project. Alarms can publish to the topic, but notifications will not reach a person or external system until a subscription is configured and confirmed.
- CloudWatch metric filters are deliberately limited examples. They do not replace a managed detection service, SIEM, incident-response process or comprehensive threat model.
- The 90-day CloudWatch Logs retention is an example setting and must be aligned with business, legal and regulatory requirements.
- CloudTrail management events are enabled; data events for S3 objects and Lambda functions are not configured. Add data-event selectors where workload risk and cost justify them.
- This project does not configure AWS Config, GuardDuty, Security Hub, organization-wide delegated administration, cross-account log aggregation or automated remediation.
- Costs may arise from CloudTrail delivery, S3 storage and requests, CloudWatch Logs ingestion/storage, metric filters, alarms and SNS usage.

## Review checklist

- [ ] Confirm the account ID and globally unique bucket name.
- [ ] Review the S3 bucket policy and CloudTrail source ARN scoping.
- [ ] Confirm public access is blocked and transport is enforced.
- [ ] Decide whether SSE-KMS and Object Lock are required.
- [ ] Test metric filters against representative event records.
- [ ] Configure and confirm alert subscriptions.
- [ ] Set retention and lifecycle policies to organizational requirements.
- [ ] Review service quotas, regional requirements and expected monthly cost.

## Security scope

This project demonstrates logging and basic alerting design. It is not a formal security audit, penetration test, compliance certification or guarantee that all suspicious activity will be detected.
