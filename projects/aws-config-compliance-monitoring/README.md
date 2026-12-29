# AWS Config Compliance Monitoring

## Objective

Demonstrate continuous configuration recording and a small set of AWS Config managed rules that evaluate selected security controls. The project uses Terraform to configure an AWS Config recorder, a protected S3 delivery bucket and managed compliance rules.

This is a plan-only infrastructure example. It has **not been applied** and does not represent an active recorder or live compliance assessment.

## Architecture

1. AWS Config assumes a dedicated IAM role with the AWS-managed `AWS_ConfigRole` policy.
2. A configuration recorder is configured to record supported resource types in the selected Region.
3. Configuration history and snapshots are delivered to a dedicated S3 bucket.
4. The bucket blocks public access, enables versioning and default SSE-S3 encryption, and denies insecure transport.
5. Three AWS managed Config rules evaluate selected security conditions.

## Resources

- `aws_config_configuration_recorder` and `aws_config_configuration_recorder_status`: configure and enable recording.
- `aws_config_delivery_channel`: delivers configuration history and snapshots to S3.
- `aws_s3_bucket`, public access block, versioning, encryption and bucket policy: provide a protected delivery destination.
- `aws_iam_role` and policy attachment: allow AWS Config to record and deliver configuration data.
- `aws_config_config_rule`: evaluates S3 public-read settings, EBS volume encryption and unrestricted SSH ingress.

## Managed rules in this example

| Rule | Security intent |
|---|---|
| `S3_BUCKET_PUBLIC_READ_PROHIBITED` | Detect S3 buckets configured to allow public read access. |
| `ENCRYPTED_VOLUMES` | Check whether attached EBS volumes are encrypted. |
| `INCOMING_SSH_DISABLED` | Detect security groups that allow unrestricted incoming SSH access. |

These rules evaluate specific resource configurations. They do not prove that an entire workload or account is secure, and rule results may depend on resource availability and recording scope.

## Configuration

Defaults are deliberately illustrative:

- Region: `af-south-1`
- Account ID: `123456789012` (placeholder; replace before deployment)
- S3 bucket: `replace-with-globally-unique-config-bucket` (placeholder; replace with a globally unique name)

The bucket policy scopes AWS Config delivery to the configured account and Region. Confirm the account ID, bucket name, Region coverage and recording requirements before considering deployment. The example excludes global IAM resource recording and configures one Region only.

## Validation

Run from the repository root:

~~~powershell
terraform -chdir=projects/aws-config-compliance-monitoring fmt -check
terraform -chdir=projects/aws-config-compliance-monitoring init
terraform -chdir=projects/aws-config-compliance-monitoring validate
terraform -chdir=projects/aws-config-compliance-monitoring plan
~~~

The GitHub Actions workflow runs formatting, provider initialization, validation and an offline plan. It skips live AWS credential and account checks for plan-only CI validation.

## Security considerations

- The S3 bucket has all four public-access-block settings enabled.
- Default server-side encryption uses SSE-S3 (AES256). This example does not configure a customer-managed KMS key.
- Bucket versioning is enabled, but it is not an immutable archive or a substitute for S3 Object Lock.
- The bucket policy allows the AWS Config service principal to check the bucket ACL and deliver objects, with source account and source ARN conditions.
- The policy denies S3 requests that do not use secure transport.
- The IAM role uses the AWS-managed `AWS_ConfigRole` policy. Review its current permissions and organizational requirements before deployment.
- The example records supported resource types in one Region. It does not configure an organization-wide recorder, aggregator, delegated administrator or multi-Region rollout.
- No notification topic, remediation action or automated response is configured.

## Cost and operational boundaries

AWS Config charges can include configuration items recorded, rule evaluations, conformance packs and other enabled features. S3 storage and requests may also incur charges. Review current regional pricing and estimate expected resource volume before enabling recording and rules in a live account.

Initial evaluations may take time after the recorder and rules are enabled. A compliant result is not a security certification, and a noncompliant result requires investigation and ownership. Define exception handling, remediation responsibilities and review frequency.

No `terraform apply` has been run; no AWS resources have been created by this project. CI does not connect to an AWS account or verify live compliance results.

## Review checklist

- [ ] Replace the example account ID and S3 bucket name.
- [ ] Confirm the AWS Region and whether multi-Region or organization-wide aggregation is required.
- [ ] Review AWS Config recorder scope and global resource recording requirements.
- [ ] Review the AWS-managed rule identifiers and their applicability to the workload.
- [ ] Estimate AWS Config and S3 costs for expected resource and evaluation volume.
- [ ] Decide whether SSE-KMS, Object Lock, lifecycle management or centralized logging is required.
- [ ] Define alerting, exception approval, remediation ownership and evidence-retention procedures.
- [ ] Test rule evaluations and expected compliance results in a controlled account before production use.

## Scope

This project demonstrates a foundational AWS Config recording and managed-rule pattern. It is not a complete compliance program, security audit, penetration test, incident-response system or compliance certification.
