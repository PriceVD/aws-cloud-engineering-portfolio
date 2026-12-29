# GuardDuty Threat Detection and EventBridge Alerting

## Objective

Demonstrate how Amazon GuardDuty findings can be routed through Amazon EventBridge to an Amazon SNS topic. The project enables a GuardDuty detector, filters findings by severity and grants the specific EventBridge rule permission to publish to the topic.

This is a Terraform design and validation example. It has **not been applied** and does not represent an enabled GuardDuty detector or deployed alerting pipeline.

## Architecture

1. Amazon GuardDuty is enabled in the configured AWS Region.
2. GuardDuty publishes findings to EventBridge.
3. An EventBridge rule matches GuardDuty Finding events whose severity is at or above the configured threshold.
4. The matching event is sent to an SNS topic.
5. An SNS topic policy permits publishing only from the specific EventBridge rule ARN.

## Resources

- `aws_guardduty_detector`: enables GuardDuty in one Region.
- `aws_cloudwatch_event_rule`: filters GuardDuty findings using the configured minimum severity.
- `aws_sns_topic`: destination for matching findings.
- `aws_sns_topic_policy`: grants the EventBridge service permission to publish, restricted by the rule ARN.
- `aws_cloudwatch_event_target`: connects the EventBridge rule to SNS.

## Configuration

The example defaults to:

- Region: `af-south-1`
- Minimum finding severity: `4` (configurable from 1 to 10)
- SNS topic name: `guardduty-security-findings`

Review the Region, severity threshold, topic naming and organizational requirements before considering deployment. GuardDuty is a regional service; enable and manage it in every Region required by your security operating model.

## Validation

Run the following commands from the repository root:

~~~powershell
terraform -chdir=projects/guardduty-eventbridge-alerting fmt -check
terraform -chdir=projects/guardduty-eventbridge-alerting init
terraform -chdir=projects/guardduty-eventbridge-alerting validate
terraform -chdir=projects/guardduty-eventbridge-alerting plan
~~~

The GitHub Actions workflow runs formatting, initialization, validation and an offline plan. The workflow skips live AWS credential/account checks for this plan-only validation.

## Security considerations

- The SNS topic policy restricts publishing to the exact EventBridge rule ARN rather than granting broad service-wide publish access.
- The severity threshold is configurable. Lower thresholds increase notification volume; thresholds that are too high may hide findings that warrant investigation.
- Event delivery and alert publication do not themselves constitute incident response. A documented triage process, ownership, escalation path and response playbooks are still required.
- Add a confirmed SNS email, HTTPS or incident-management subscription through an approved process before expecting notifications to reach responders.
- Consider dead-letter queues, retry behavior, cross-account routing and centralized security operations for a larger environment.
- GuardDuty findings are not a complete substitute for CloudTrail review, AWS Security Hub, AWS Config, endpoint telemetry or a SIEM.

## Cost and operational boundaries

- GuardDuty has usage-based charges. Costs depend on monitored data sources, event volume, enabled protection plans and Region. Review current AWS pricing and estimate expected usage before enabling it in a live account.
- SNS and EventBridge may also incur charges based on publishing, delivery and event volume.
- This example enables one detector in one Region. It does not configure organization-wide delegated administration or multi-Region rollout.
- No SNS subscription is created.
- No automated remediation, Lambda response function, ticket creation or containment action is configured.
- No live GuardDuty findings are generated or tested by this repository validation.
- No `terraform apply` has been run; no AWS resources have been created by this project.

## Review checklist

- [ ] Confirm the target AWS account and Region strategy.
- [ ] Review GuardDuty data sources, protection plans and expected cost.
- [ ] Select a severity threshold appropriate to the response team's capacity.
- [ ] Test the EventBridge pattern against representative GuardDuty finding events in a controlled account.
- [ ] Configure and confirm an approved SNS subscription.
- [ ] Define alert ownership, triage, escalation and response procedures.
- [ ] Review whether multi-Region and organization-wide GuardDuty administration are required.

## Scope

This project demonstrates a basic event-driven finding notification path. It is not a complete SOC/SIEM implementation, incident-response automation, security audit, penetration test or compliance certification.
