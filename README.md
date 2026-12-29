# AWS Cloud Engineering Portfolio

A practical portfolio demonstrating AWS infrastructure operations, Windows-based cloud services, networking, identity, storage, security analysis, and Infrastructure as Code (IaC) design.

This repository is a curated, public-facing companion to a more detailed private engineering lab. It focuses on technical approach, documented design decisions, validation, and lessons learned without publishing account-specific or environment-sensitive information.

## Engineering areas

- **AWS infrastructure:** EC2, VPC, S3, RDS, CloudWatch, Lambda, CloudFront and SNS.
- **End-user computing:** Amazon WorkSpaces and Amazon AppStream 2.0.
- **Storage:** Amazon FSx for Windows File Server and FSx for NetApp ONTAP.
- **Identity:** AWS IAM, AWS Directory Service and Microsoft Active Directory integrations.
- **Networking:** VPC design, routing, connectivity analysis, DNS and security controls.
- **Automation and IaC:** Terraform modules, formatting, planning and static analysis.
- **Operations:** structured troubleshooting, diagnostic evidence, root-cause analysis and customer communication.

## Portfolio guide

| Document | What it covers |
|---|---|
| [Architecture overview](docs/architecture.md) | Logical lab architecture and design boundaries |
| [AWS services and operations](docs/aws-services-and-operations.md) | Services, support areas and operational problem-solving |
| [Terraform work](docs/terraform-work.md) | Reusable examples, plan results and validation approach |
| [Security review](docs/security-review.md) | Security observations, risk areas and improvement themes |
| [Recruiter guide](docs/recruiter-guide.md) | Suggested reading path and interview discussion topics |

## Important implementation boundaries

This portfolio distinguishes between hands-on AWS lab configuration and Terraform engineering work:

- The personal AWS lab includes resources configured and investigated through the AWS Management Console.
- Terraform examples are a separate workstream demonstrating infrastructure design, reusable configuration, formatting, static validation and plan review.
- The Terraform plans documented here were reviewed but **not applied**. They must not be interpreted as deployed Terraform-managed infrastructure.
- A successful validation workflow demonstrates that configured checks ran; it is not a certification of security or production readiness.
- No claim is made that every possible cross-region path or application flow has been end-to-end tested.

## Engineering approach

My approach is to understand the intended architecture, gather relevant diagnostic evidence, isolate the failing layer, validate assumptions, and communicate findings and remediation options clearly. I aim to make infrastructure understandable and repeatable while documenting limitations and areas for improvement.

## About

I am an AWS Cloud Engineer with experience in cloud support and systems engineering. My work spans Windows-based cloud services, infrastructure troubleshooting, networking, identity, storage and security. I am continuing to deepen my cloud engineering capabilities through practical lab work, Terraform and structured technical documentation.

## Repository safety

This public repository intentionally excludes credentials, tokens, account and resource identifiers, private IP addresses, internal DNS names, customer information, certificates, secrets and other environment-specific details. Examples use generic names and illustrative values where needed.

---

*This is an evolving engineering portfolio. Documentation describes the work and validation completed to date; it does not imply that every design has been deployed or production-hardened.*
