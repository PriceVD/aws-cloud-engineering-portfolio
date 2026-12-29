# Cloud Security Review

## Purpose

Security review is treated as an ongoing engineering activity rather than a one-time pass/fail result. This document records the security principles, risk areas and improvement priorities considered across the lab and Terraform examples.

This is a sanitized summary. It intentionally excludes account identifiers, resource identifiers, IP addresses, internal DNS names, ARNs, credentials and other environment-specific details.

## Security domains

### Identity and access management

- Apply least-privilege principles to IAM policies and roles.
- Review broad or wildcard permissions and narrow actions and resources where practical.
- Separate administrative access from workload permissions.
- Review directory integration and authentication dependencies as part of the access-control design.
- Consider how access is granted, monitored, reviewed and recovered.

### Network security and exposure

- Review inbound rules for unnecessary public exposure.
- Prefer narrowly scoped source ranges and required ports over broad access.
- Confirm that outbound rules reflect workload requirements.
- Check route tables and network paths alongside security-group rules; a restrictive rule alone does not establish end-to-end isolation.
- Consider segmentation and trust boundaries when assessing connectivity.

### Authentication resilience

- Consider recovery and availability when adding multi-factor authentication dependencies.
- Document operational recovery paths and dependency failure scenarios.
- Avoid treating the presence of an MFA component as proof that every authentication path is protected or resilient.

### Threat protection and security technologies

My broader technical exposure includes environments and technologies involving firewalls, intrusion detection and prevention systems (IDS/IPS), DDoS protection, hardware security modules (HSMs) and PCI-related controls. These are included as areas of professional technical exposure; this document does not claim that the personal lab implements a complete enterprise security stack.

### Monitoring and operations

- Define useful metrics, logs and alarms for important services.
- Review alert thresholds, notification paths and ownership.
- Distinguish insufficient monitoring data from evidence that a system is healthy.
- Maintain a repeatable process for collecting diagnostic evidence during incidents.
- Use monitoring evidence to support investigation and follow-up.

### Infrastructure as Code

- Run formatting and static analysis as part of the development workflow.
- Review plan output before any apply operation.
- Treat scanner findings as items for investigation, not as a complete measure of security.
- Keep secrets and environment-specific values out of source control.
- Validate changes in a controlled environment before considering deployment.

## Findings and limitations

Historical static-analysis results included findings that required review. The recorded baseline of 10 Checkov findings is historical and must not be presented as a current count. The workflow's soft-fail configuration means a successful run does not mean every check passed or every risk was remediated.

Some examples intentionally demonstrate configuration patterns that require further hardening before real deployment. For example, broad network rules or IAM permissions should be evaluated against the actual workload and narrowed where possible.

## Improvement priorities

1. Tighten network rules to the minimum required sources, ports and destinations.
2. Review IAM permissions for least privilege.
3. Improve monitoring coverage and actionable alerting.
4. Document authentication recovery and dependency failure scenarios.
5. Re-run static analysis against the current code and track remediation.
6. Validate changes in a controlled environment before considering deployment.

## Security statement

This document is an engineering review summary, not an audit, penetration test, compliance attestation or guarantee of production security. The documented principles and review areas demonstrate a security-minded engineering approach; they do not claim that every recommendation has already been implemented.
