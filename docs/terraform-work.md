# Terraform Work

## Overview

The Terraform workstream demonstrates infrastructure-as-code practices through small, focused examples. It is separate from the console-configured AWS lab.

The emphasis is on reusable configuration, readable module structure, formatting, plan interpretation and static analysis. The configurations and plans are learning and portfolio artifacts, not evidence of Terraform-managed production infrastructure.

## Examples and reviewed plans

The following plan results were recorded during validation:

| Example | Planned creates | Changes | Destroys | Scope |
|---|---:|---:|---:|---|
| Multi-AZ VPC | 15 | 0 | 0 | VPC, subnets across two Availability Zones, internet gateway, route tables and associations, and security-group configuration |
| Security group | 3 | 0 | 0 | Example HTTPS security group using an illustrative VPC input |
| Private EC2 | 16 | 0 | 0 | Private EC2 example with encrypted EBS volumes, an instance role and IMDSv2 requirement |
| **Total** | **34** | **0** | **0** | Plan-only validation |

**Important: none of these plans was applied.** The counts describe Terraform's proposed actions at the time of review, not deployed resources.

## Design observations

### Multi-AZ VPC

The example models public and private subnets across two Availability Zones, an internet gateway and route-table associations. The reviewed configuration did not include NAT Gateways. As a result, the private subnet design should not be described as having general outbound IPv4 internet access.

### Security group

The example defines an HTTPS ingress rule and outbound access. The VPC ID is an input placeholder for the example and must be supplied before a plan can be evaluated against a real target VPC. It is not a deployed security group.

### Private EC2

The example models a private instance without a public IP, encrypted gp3 EBS volumes, an IAM instance role with the AmazonSSMManagedInstanceCore managed policy, and IMDSv2 enforcement. The SSM VPC endpoint option was disabled in the reviewed configuration. No claim is made that Session Manager connectivity was tested or that the additional data volume was mounted on a running instance.

## Validation practices

Validation performed on the local working copy included:

- `terraform fmt -check -recursive`
- `terraform plan` for the documented examples
- Review of planned resource actions and security-relevant settings
- Git status review to confirm the working tree was clean at the time recorded
- GitHub Actions checks, including static analysis with Checkov

The recorded workflow completed its configured jobs. A historical Checkov baseline recorded 68 passed checks and 10 findings. That figure is a historical snapshot, not a current scan result or a security certification. The workflow used soft-fail behaviour, so a successful workflow run should not be interpreted as proof that no findings exist.

## What I learned

- A plan is a proposal, not evidence of deployment.
- Network design must account for routing dependencies such as NAT and VPC endpoints.
- IAM permissions and security-group rules deserve deliberate review before deployment.
- Static analysis is useful for surfacing issues, but findings still require context and remediation.
- Documentation should state both what a configuration does and what has not been tested.

## Safe interpretation

This work demonstrates Terraform authoring and validation practices. It does not demonstrate that the examples have been applied, that live infrastructure is Terraform-managed, or that the configurations are production-ready.

## Security-focused Terraform projects

The public repository contains ten independently documented security-focused Terraform examples:

- **IAM least privilege:** an EC2 workload role with bucket-scoped S3 read permissions.
- **VPC network segmentation:** public ingress, private application and isolated data tiers with restricted traffic flows.
- **CloudTrail security monitoring:** multi-Region management-event logging with selected CloudWatch detections.
- **GuardDuty EventBridge alerting:** severity-filtered GuardDuty findings routed to SNS.
- **AWS Config compliance monitoring:** configuration recording and selected managed security rules.
- **KMS encryption and key management:** a customer-managed KMS key, rotation and S3 SSE-KMS defaults.
- **VPC Flow Logs monitoring:** network-flow visibility, rejected-traffic metrics and CloudWatch alerting.
- **Security Hub posture management:** Foundational Security Best Practices findings routed through EventBridge.
- **Secrets Manager credentials:** secret metadata and narrowly scoped workload retrieval permissions.
- **Incident response event routing:** selected authentication and authorization events routed to encrypted SQS queues with a dead-letter path.

Each project is a focused design example, not a deployed end-to-end security platform. CI formatting, initialization, validation and offline plan checks do not prove live AWS behavior. No `terraform apply` has been run for these portfolio projects. See the individual project READMEs for exact scope and limitations.
