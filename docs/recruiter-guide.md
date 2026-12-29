# Recruiter and Interview Guide

## Suggested reading path

If you are reviewing this portfolio for a cloud engineering role, the following order provides a concise overview:

1. **[README](../README.md):** summary of the portfolio and the distinction between lab work and Terraform examples.
2. **[Architecture overview](architecture.md):** high-level view of the infrastructure areas and their relationships.
3. **[AWS services and operations](aws-services-and-operations.md):** service exposure and troubleshooting approach.
4. **[Terraform work](terraform-work.md):** examples, plan review and validation practices.
5. **[Security review](security-review.md):** security observations, limitations and improvement priorities.
6. **[Terraform project catalogue](terraform-project-catalogue.md):** what each project builds and the engineering concepts it demonstrates.
7. **[Security design review observations](security-design-review-observations.md):** prioritised design considerations and recommended follow-up work, not live findings.
8. **[VPC segmentation case study](case-studies/vpc-network-segmentation.md):** a deeper walkthrough of network boundaries, Terraform decisions and validation limits.

## Project catalogue

The ten focused Terraform examples are linked below. Each README explains its architecture, security decisions, validation and limitations.

1. [IAM least privilege](../projects/iam-least-privilege/README.md)
2. [VPC network segmentation](../projects/vpc-network-segmentation/README.md)
3. [CloudTrail security monitoring](../projects/cloudtrail-security-monitoring/README.md)
4. [GuardDuty threat detection and EventBridge alerting](../projects/guardduty-eventbridge-alerting/README.md)
5. [AWS Config compliance monitoring](../projects/aws-config-compliance-monitoring/README.md)
6. [KMS encryption and key management](../projects/kms-encryption-key-management/README.md)
7. [VPC Flow Logs and network monitoring](../projects/vpc-flow-logs-monitoring/README.md)
8. [Security Hub posture management](../projects/security-hub-posture-management/README.md)
9. [Secrets Manager and secure credentials](../projects/secrets-manager-credentials/README.md)
10. [Incident response event routing](../projects/incident-response-event-routing/README.md)

For a short interview walkthrough, start with IAM least privilege, VPC network segmentation, then CloudTrail or GuardDuty. These give a clear progression from preventive controls to network boundaries and detection.

## Topics I can discuss

- Troubleshooting Windows-based AWS workloads.
- Investigating Amazon WorkSpaces and AppStream 2.0 issues.
- Amazon FSx and Microsoft Active Directory integration considerations.
- Separating identity, network, operating-system and service-level causes during troubleshooting.
- VPC routing and security-group design.
- Terraform module structure, plan interpretation and static validation.
- Reviewing IAM and network exposure through a security-focused lens.
- Communicating technical evidence, root-cause analysis and remediation options.

## Example interview questions

### Architecture and networking

- How would you investigate a workload that cannot reach a required service?
- How do route tables, security groups and network ACLs contribute to connectivity?
- What additional design components may be required for private subnets to reach AWS services?

### Identity and end-user computing

- How would you isolate a WorkSpaces connectivity issue from an authentication issue?
- What would you check when a directory-integrated application has intermittent authentication failures?
- What dependencies would you consider when troubleshooting file access from a virtual desktop?

### Terraform and delivery

- What does a Terraform plan tell you, and what does it not tell you?
- Why should plan output be reviewed before applying infrastructure?
- How would you handle static-analysis findings in a CI workflow?

### Security and operations

- How would you narrow a broadly permissive security-group rule?
- What makes an alert actionable?
- How do you communicate a root cause when the evidence is incomplete?

## Transparency

The portfolio deliberately distinguishes practical lab experience from plan-only IaC work. Terraform examples were planned and reviewed but not applied. The documents also avoid claiming that every cross-region path, authentication scenario or production control has been fully tested.

I welcome technical discussion about the design choices, troubleshooting approach, validation process and next improvements.
