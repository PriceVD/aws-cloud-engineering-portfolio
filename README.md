# AWS Cloud Engineering & Security Portfolio

A practical portfolio focused on AWS cloud engineering, infrastructure operations and security-minded design. It documents work across cloud infrastructure, Windows-based services, networking, identity, storage, troubleshooting, security analysis and Infrastructure as Code (IaC).

This repository is a curated, public-facing companion to a more detailed private engineering lab. It focuses on technical approach, documented design decisions, validation, security considerations and lessons learned without publishing account-specific or environment-sensitive information.

## Automated validation

The following project-specific GitHub Actions workflows check Terraform formatting, initialize providers, validate configuration and generate an offline plan. They do not authenticate to a live AWS account, deploy resources or test runtime service behavior.

[![AWS Config validation](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-aws-config-validation.yml/badge.svg?branch=security%2Faws-config-compliance-monitoring)](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-aws-config-validation.yml)
[![CloudTrail validation](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-cloudtrail-validation.yml/badge.svg?branch=security%2Fcloudtrail-security-monitoring)](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-cloudtrail-validation.yml)
[![GuardDuty validation](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-guardduty-validation.yml/badge.svg?branch=security%2Fguardduty-eventbridge-alerting)](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-guardduty-validation.yml)
[![Incident response validation](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-incident-response-validation.yml/badge.svg?branch=security%2Fincident-response-event-routing)](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-incident-response-validation.yml)
[![KMS validation](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-kms-encryption-validation.yml/badge.svg?branch=security%2Fkms-encryption-key-management)](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-kms-encryption-validation.yml)
[![Secrets Manager validation](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-secrets-manager-validation.yml/badge.svg?branch=security%2Fsecrets-manager-credentials)](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-secrets-manager-validation.yml)
[![Security Hub validation](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-security-hub-validation.yml/badge.svg?branch=security%2Fsecurity-hub-posture-management)](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-security-hub-validation.yml)
[![VPC Flow Logs validation](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-vpc-flow-logs-validation.yml/badge.svg?branch=security%2Fvpc-flow-logs-monitoring)](https://github.com/PriceVD/aws-cloud-engineering-portfolio/actions/workflows/terraform-vpc-flow-logs-validation.yml)

These badges cover the eight projects with dedicated GitHub Actions workflows. The IAM and VPC segmentation examples have separate documented validation history. Badge status is workflow-specific and should not be interpreted as a security certification or proof of deployment.

## Core engineering areas

- **Cloud security:** IAM and access-control principles, network security, security-group review, infrastructure hardening and security analysis.
- **AWS infrastructure:** EC2, VPC, S3, RDS, CloudWatch, Lambda, CloudFront and SNS.
- **Network and threat protection:** networking, routing, DNS, firewalls, IDS/IPS and DDoS-protection concepts and operational exposure.
- **Identity and authentication:** AWS IAM, AWS Directory Service, Microsoft Active Directory integrations and authentication troubleshooting.
- **End-user computing:** Amazon WorkSpaces and Amazon AppStream 2.0.
- **Storage:** Amazon FSx for Windows File Server and FSx for NetApp ONTAP.
- **Automation and IaC:** Terraform modules, formatting, planning and static analysis.
- **Operations:** structured troubleshooting, diagnostic evidence, root-cause analysis and customer communication.

## Security-minded engineering approach

I approach cloud infrastructure with security as a design and operational consideration. Key areas of focus include least-privilege access, reducing unnecessary network exposure, reviewing authentication dependencies, protecting infrastructure configuration, monitoring important events and validating changes before deployment.

My broader technical exposure includes security technologies and environments involving firewalls, IDS/IPS, DDoS protection, HSMs and PCI-related controls. The portfolio distinguishes this professional exposure from the specific configurations and validation demonstrated in the lab.

## Security project architecture at a glance

The diagram below summarises the security patterns explored across the Terraform projects. These are **separate, independently validated examples**; the arrows show conceptual relationships, not a single deployed or integrated AWS environment.

```mermaid
flowchart TB
    subgraph PREVENT["Preventive controls"]
        IAM["IAM least privilege<br/>Workload role and scoped permissions"]
        VPC["VPC segmentation<br/>Ingress → application → data"]
        KMS["KMS encryption<br/>Key policy, rotation and SSE-KMS"]
        SM["Secrets Manager<br/>Scoped secret retrieval"]
    end

    subgraph DETECT["Visibility and detection"]
        CT["CloudTrail<br/>Management event logging"]
        GD["GuardDuty<br/>Threat findings"]
        CFG["AWS Config<br/>Managed configuration rules"]
        FL["VPC Flow Logs<br/>Network traffic records"]
        SH["Security Hub<br/>Security posture findings"]
    end

    subgraph RESPOND["Event routing and triage"]
        EB["EventBridge<br/>Finding and event matching"]
        SNS["SNS<br/>Notification destination"]
        SQS["Encrypted SQS + DLQ<br/>Triage event intake"]
        CW["CloudWatch<br/>Metrics and alarms"]
    end

    IAM -. "workload access pattern" .-> SM
    VPC -. "network boundary pattern" .-> FL
    CT --> CW
    GD --> EB
    SH --> EB
    FL --> CW
    EB --> SNS
    EB --> SQS
    CW --> SNS
```

The examples demonstrate preventive, detective and response-routing design patterns. They do not establish that a complete security operations platform is deployed. Individual project READMEs describe exact resource scope, validation and limitations.

## Portfolio guide

| Document / project | What it covers |
|---|---|
| [Architecture overview](docs/architecture.md) | Logical lab architecture and design boundaries |
| [AWS services and operations](docs/aws-services-and-operations.md) | Services, support areas, security considerations and operational problem-solving |
| [Terraform work](docs/terraform-work.md) | Terraform examples, plan results and validation approach |
| [Terraform project catalogue](docs/terraform-project-catalogue.md) | What was built and the engineering concepts demonstrated by all ten projects |
| [Security review](docs/security-review.md) | Security principles, risk areas and improvement themes |
| [Security design review observations](docs/security-design-review-observations.md) | Prioritised design observations, rationale and recommended next steps (not live findings) |
| [VPC segmentation case study](docs/case-studies/vpc-network-segmentation.md) | Detailed design rationale, traffic boundaries, validation evidence and trade-offs |
| [Recruiter guide](docs/recruiter-guide.md) | Suggested reading path, project catalogue and interview discussion topics |
| [IAM least privilege](projects/iam-least-privilege/README.md) | EC2 workload role with bucket-scoped S3 read permissions |
| [VPC network segmentation](projects/vpc-network-segmentation/README.md) | Public ingress, private application and isolated data subnet tiers |
| [CloudTrail security monitoring](projects/cloudtrail-security-monitoring/README.md) | Multi-Region management-event logging and selected CloudWatch detections |
| [GuardDuty threat detection](projects/guardduty-eventbridge-alerting/README.md) | Severity-filtered GuardDuty findings routed through EventBridge |
| [AWS Config compliance monitoring](projects/aws-config-compliance-monitoring/README.md) | Configuration recording and selected managed security rules |
| [KMS encryption and key management](projects/kms-encryption-key-management/README.md) | Customer-managed KMS key design and S3 SSE-KMS configuration |
| [VPC Flow Logs monitoring](projects/vpc-flow-logs-monitoring/README.md) | VPC traffic logging, rejected-traffic metric and alarm |
| [Security Hub posture management](projects/security-hub-posture-management/README.md) | Foundational Security Best Practices findings and event routing |
| [Secrets Manager credentials](projects/secrets-manager-credentials/README.md) | Secret metadata and narrowly scoped workload retrieval permissions |
| [Incident response event routing](projects/incident-response-event-routing/README.md) | EventBridge-to-SQS security event intake, DLQ and alarm pattern |

## Important implementation boundaries

This portfolio distinguishes between hands-on AWS lab configuration and Terraform engineering work:

- The personal AWS lab includes resources configured and investigated through the AWS Management Console.
- Terraform examples are a separate workstream demonstrating infrastructure design, reusable configuration, formatting, static validation and plan review.
- The Terraform plans documented here were reviewed but **not applied**. They must not be interpreted as deployed Terraform-managed infrastructure.
- A successful validation workflow demonstrates that configured checks ran; it is not a certification of security or production readiness.
- No claim is made that every possible cross-region path or application flow has been end-to-end tested.
- Security observations are engineering review notes, not evidence of a formal audit, penetration test or compliance certification.

## Engineering approach

My approach is to understand the intended architecture, identify trust boundaries, gather relevant diagnostic evidence, isolate the failing layer, evaluate security implications, validate assumptions and communicate findings and remediation options clearly. I aim to make infrastructure understandable and repeatable while documenting limitations and areas for improvement.

## Current focus and roadmap

The current focus is improving the quality of the engineering evidence and making each design easier to explain in a technical review.

Planned next steps:

1. **Strengthen design evidence:** document review observations, rationale, trade-offs and recommended remediation without presenting design notes as live security findings.
2. **Improve validation depth:** evaluate additional static-analysis and linting checks, then document findings and remediation accurately.
3. **Add operational test plans:** define how to verify alert delivery, event patterns, network paths and recovery behavior in a controlled AWS environment before relying on them.
4. **Deepen selected security patterns:** further examine CloudTrail data-event scope, KMS administrator separation, workload identity boundaries and alert ownership.
5. **Publish technical case studies:** write sanitized, evidence-based explanations of troubleshooting methods and architecture decisions.

Any future live AWS testing or deployment will be treated as a separate activity, with explicit scope, cost review and approval. The existing Terraform projects remain plan-only until such work is deliberately authorized and completed.

## About

I am an AWS Cloud Engineer with a background in cloud support, systems engineering and data engineering, and a growing focus on cloud security. Since 2022, my AWS work has centred on Windows-based cloud services and technical support, including infrastructure troubleshooting across networking, identity, directory services, end-user computing and storage. Earlier data-engineering experience adds a complementary perspective on data platforms and operational problem-solving.

A differentiator in my technical background is the combination of AWS cloud services with Windows and Microsoft Active Directory-related troubleshooting, alongside exposure to security technologies and environments involving firewalls, IDS/IPS, DDoS protection, HSMs and PCI-related controls. I am building on that foundation through focused Terraform projects covering IAM, network segmentation, encryption, monitoring and event routing. The Terraform examples are documented as plan-only work and are not presented as deployed AWS infrastructure.

## Repository safety

This public repository intentionally excludes credentials, tokens, account and resource identifiers, private IP addresses, internal DNS names, customer information, certificates, secrets and other environment-specific details. Examples use generic names and illustrative values where needed.

---

*This is an evolving engineering portfolio. Documentation describes the work and validation completed to date; it does not imply that every design has been deployed or production-hardened.*
