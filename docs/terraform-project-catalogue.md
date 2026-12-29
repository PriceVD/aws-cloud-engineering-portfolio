# Terraform Security Project Catalogue

This catalogue gives a quick view of the ten focused Terraform examples in the public portfolio. Each project is independently scoped and documented; the projects are not deployed as one integrated platform.

| Project | What I built in Terraform | What the design demonstrates |
|---|---|---|
| [IAM least privilege](../projects/iam-least-privilege/README.md) | EC2-trusted IAM role, instance profile and a customer-managed policy limited to listing and reading objects in one configured S3 bucket. | Trust relationships, resource-scoped permissions and avoiding unnecessary write or administrative access. |
| [VPC network segmentation](../projects/vpc-network-segmentation/README.md) | VPC with public ingress, private application and isolated data subnet tiers, separate route tables and security-group references. | Network trust boundaries, tier-to-tier traffic restrictions, explicit egress and route-table reasoning. |
| [CloudTrail security monitoring](../projects/cloudtrail-security-monitoring/README.md) | Multi-Region management-event trail, protected S3 destination, CloudWatch Logs delivery, selected metric filters and alarms. | Audit-log delivery, log-bucket policy design, detection signals and retention trade-offs. |
| [GuardDuty EventBridge alerting](../projects/guardduty-eventbridge-alerting/README.md) | Regional GuardDuty detector, severity-filtered EventBridge rule and SNS target with a constrained topic policy. | Managed threat-finding integration, event filtering and service-to-topic authorization. |
| [AWS Config compliance monitoring](../projects/aws-config-compliance-monitoring/README.md) | Regional recorder, S3 delivery channel, service role and selected AWS managed Config rules. | Configuration recording, managed rule selection and the boundary between monitoring and remediation. |
| [KMS encryption and key management](../projects/kms-encryption-key-management/README.md) | Regional customer-managed KMS key with rotation, alias, scoped workload cryptographic policy and S3 SSE-KMS defaults. | Encryption-at-rest design, key-use permissions, rotation and key-governance considerations. |
| [VPC Flow Logs monitoring](../projects/vpc-flow-logs-monitoring/README.md) | Flow Logs for an existing VPC, CloudWatch Logs delivery, rejected-record metric, alarm and SNS action. | Network metadata visibility, least-privilege log delivery and alert tuning. |
| [Security Hub posture management](../projects/security-hub-posture-management/README.md) | Regional Security Hub configuration, Foundational Security Best Practices standard and EventBridge-to-SNS finding route. | Security posture aggregation, severity filtering and the need for triage ownership. |
| [Secrets Manager credentials](../projects/secrets-manager-credentials/README.md) | Secret metadata, TLS-enforcing resource policy, EC2 workload role and read-only access to one secret. | Runtime secret retrieval patterns and keeping secret values out of source control and Terraform configuration. |
| [Incident response event routing](../projects/incident-response-event-routing/README.md) | EventBridge rules, encrypted SQS triage and dead-letter queues, queue policies and DLQ alarm. | Durable event intake, scoped event publishing, failed-delivery handling and operational readiness. |

## Shared engineering practices

Across the examples, the workflow emphasizes:

- Readable, focused Terraform configurations with explicit inputs and outputs.
- Formatting, provider initialization, Terraform validation and offline plan review in GitHub Actions.
- Review of IAM trust, permission scope, network exposure, encryption and event-delivery boundaries.
- Documentation of costs, prerequisites, operational dependencies and limitations.
- Clear separation between source-code validation and live AWS behavior.

## Validation and implementation status

The project workflows validate source configuration and generate offline plans using placeholder values where required. They do not authenticate to a live AWS account or test runtime service behavior.

**None of these ten Terraform projects has been applied.** Resource counts in plans are proposed actions only. The projects should be described as Terraform design and validation examples, not deployed infrastructure, production-ready modules or a complete security platform.

For exact prerequisites, resource scope, commands and limitations, use each linked project README.
