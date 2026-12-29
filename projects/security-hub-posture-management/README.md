# AWS Security Hub Posture Management

## Objective

Enable AWS Security Hub in one Region, subscribe to the AWS Foundational Security Best Practices standard, and route new active HIGH/CRITICAL findings through EventBridge to an SNS topic for triage.

This is a plan-only Terraform example. It has **not been applied** to an AWS account.

## Architecture

1. Enable Security Hub for the configured account and Region.
2. Subscribe to AWS Foundational Security Best Practices v1.0.0.
3. Configure Security Hub to generate findings at the security-control level and automatically enable newly introduced controls.
4. Match new, active findings at the configured severity threshold.
5. Route matching findings through EventBridge to an SNS topic.
6. Constrain the SNS topic policy to the specific EventBridge rule ARN.

## Resources

- Security Hub account configuration.
- AWS Foundational Security Best Practices standards subscription.
- EventBridge rule and SNS target.
- SNS topic policy permitting only the named EventBridge rule to publish.

## Configuration

- Region defaults to af-south-1.
- Account ID is an illustrative 12-digit placeholder and must be replaced before deployment.
- Severity defaults to HIGH, which includes both HIGH and CRITICAL findings. Set CRITICAL to route only critical findings.

Security Hub is account- and Region-specific. Confirm that the standard version is available in the selected Region and review the impact of enabling controls before deployment.

## Validation

From the repository root:

~~~powershell
terraform -chdir=projects/security-hub-posture-management fmt -check
terraform -chdir=projects/security-hub-posture-management init
terraform -chdir=projects/security-hub-posture-management validate
terraform -chdir=projects/security-hub-posture-management plan
~~~

The GitHub Actions workflow runs formatting, provider initialization, validation and an offline plan. It skips live AWS credential/account checks.

## Security and operational considerations

- Security Hub charges are based on enabled security checks and other usage. Review current regional pricing and expected resource inventory before enabling it.
- Security Hub findings require triage, ownership, prioritization and remediation. A finding is not automatically proof of compromise.
- The SNS topic has no subscription configured. Add an approved destination and test delivery before relying on notifications.
- Security Hub standards and controls may change over time; review control changes and exceptions regularly.
- Keep the EventBridge event pattern aligned with the finding fields and workflow status used by your operating process.
- Use delegated administration and an aggregator for multi-account, multi-Region environments; those capabilities are outside this project.

## Scope and limitations

- Enables Security Hub in one account and one Region only.
- Subscribes to AWS Foundational Security Best Practices v1.0.0; it does not enable CIS or PCI standards.
- Does not configure an organization-wide delegated administrator, cross-Region aggregation or central security account.
- Does not create an SNS subscription, ticketing integration, automated remediation or incident response workflow.
- CI does not authenticate to AWS or test live findings/event delivery.
- No `terraform apply` has been run; the project is not deployed.
- This is not a complete SIEM, security audit, penetration test or compliance certification.
