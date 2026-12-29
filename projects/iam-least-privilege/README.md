# IAM Least-Privilege Role for an EC2 Workload

## Project objective

Create a dedicated IAM role for an EC2 workload that needs read-only access to **one explicitly named S3 bucket**. The project demonstrates:

- A service-specific trust policy for EC2.
- A customer-managed IAM policy with only the S3 actions required by this example.
- Resource scoping to one bucket and its objects.
- An EC2 instance profile so the role can be associated with an instance.
- Terraform validation and static security analysis.

This is a learning example, not a production-ready module for every workload. Review the permissions against the application's actual requirements before using the pattern.

## Architecture

```text
EC2 workload
    |
    | assumes role through its instance profile
    v
IAM role (trust: ec2.amazonaws.com)
    |
    | attached customer-managed policy
    v
One configured S3 bucket
    |-- s3:ListBucket on the bucket ARN
    |-- s3:GetObject on objects in that bucket
```

The role does not grant write, delete, bucket administration, or access to other buckets.

## Files

| File | Purpose |
|---|---|
| `main.tf` | IAM role, policy, policy attachment and instance profile |
| `variables.tf` | Configurable role, bucket and tagging inputs |
| `outputs.tf` | Role ARN and instance profile name |
| `terraform.tfvars.example` | Example input values (replace with your own bucket name) |

## Prerequisites

- Terraform CLI installed.
- AWS CLI configured with credentials for a non-production sandbox.
- An existing S3 bucket that you own or are authorized to use.
- Permission to create IAM roles, policies, policy attachments and instance profiles.

Do not commit real account identifiers, credentials, access keys, secrets or environment-specific values. Keep your actual `terraform.tfvars` file out of source control.

## Review the configuration

1. Copy `terraform.tfvars.example` to `terraform.tfvars`.
2. Set `bucket_name` to an existing bucket name in your test account.
3. Run the commands below.
4. Inspect the plan and confirm the policy resources refer only to the intended bucket.
5. Do not run `terraform apply` until you have reviewed the plan and confirmed the target account and permissions.

## Validation

```bash
terraform fmt -check -recursive
terraform init
terraform validate
terraform plan
```

Optional static analysis:

```bash
checkov -d .
```

A successful format, validation or scanner run is not proof of production security. Review all findings and the generated IAM policy.

## Security review checklist

- [ ] Trust policy allows only the intended AWS service to assume the role.
- [ ] S3 bucket listing is scoped to the configured bucket ARN.
- [ ] Object reads are scoped to objects under the configured bucket ARN.
- [ ] No S3 write, delete or administrative actions are granted.
- [ ] No wildcard resource grants access to unrelated buckets.
- [ ] The role is attached only to the intended workload.
- [ ] Actual application requirements have been checked before deployment.
- [ ] Terraform plan has been reviewed before any apply operation.
- [ ] Local state and variable files are not committed.

## Limitations and next steps

This example does not create an S3 bucket, configure bucket policies, enforce encryption settings on the bucket, or deploy an EC2 instance. It demonstrates the identity and permission boundary only. Bucket-level controls, encryption, logging, network paths and workload configuration must be assessed separately.

The project has been added as source code for review. It must not be described as deployed or tested in AWS until you have run and documented those steps in your own sandbox.
