# Incident Response Event Routing

## Objective

Create a durable, security-focused event intake pattern that routes selected AWS authentication and authorization events from CloudTrail through EventBridge into an encrypted SQS triage queue. Failed event deliveries are sent to a dead-letter queue (DLQ), with a CloudWatch alarm publishing to SNS when the DLQ contains messages.

This is an event-routing foundation, not an automated response system. It has **not been applied** to an AWS account.

## Architecture

1. Match failed AWS console sign-in events.
2. Match CloudTrail API calls rejected with common authorization errors.
3. Route matching events through EventBridge to an SQS triage queue.
4. Encrypt SQS messages using SQS-managed server-side encryption.
5. Configure a dead-letter queue for events that cannot be delivered after retries.
6. Alarm when the DLQ contains visible messages and publish the alarm action to SNS.

## Resources

- Two EventBridge rules and two SQS targets.
- Encrypted SQS triage queue and dead-letter queue.
- Queue resource policy that permits only the two named EventBridge rules to send messages.
- CloudWatch alarm monitoring the DLQ visible-message count.
- SNS topic for operations alarm actions.

## Event coverage

- Failed console sign-in events from the AWS sign-in service.
- CloudTrail API events with authorization error codes beginning with `AccessDenied` or `UnauthorizedOperation`.

Event availability depends on CloudTrail configuration, supported event sources and Region. Validate the actual event shape in a controlled test account before relying on these patterns.

## Validation

From the repository root:

~~~powershell
terraform -chdir=projects/incident-response-event-routing fmt -check
terraform -chdir=projects/incident-response-event-routing init
terraform -chdir=projects/incident-response-event-routing validate
terraform -chdir=projects/incident-response-event-routing plan
~~~

The GitHub Actions workflow runs formatting, provider initialization, validation and an offline plan. It skips live AWS credential/account checks.

## Incident operations

This project intentionally stops at event collection and durable triage. A production process should define:

- A named on-call owner and escalation path.
- Severity classification, investigation steps and evidence preservation.
- Correlation with identity, network, endpoint and workload telemetry.
- Queue consumers with controlled permissions, retry behavior and idempotency.
- Approved containment and recovery playbooks, including authorization and rollback.
- DLQ inspection, replay procedures, queue-age monitoring and retention controls.
- Alert delivery tests and operational ownership for the SNS destination.

## Security and operational considerations

- The SQS queues use SQS-managed server-side encryption. Consider customer-managed KMS keys where key governance requires them.
- Queue policies constrain EventBridge publishing to the two configured rule ARNs.
- The queue stores event details that may contain account, identity and resource metadata. Restrict consumer access and set retention to match incident evidence requirements.
- EventBridge retries and DLQ behavior should be tested under controlled failure conditions.
- SNS has no subscription configured; add and test an approved destination before expecting operator notifications.
- CloudTrail, EventBridge, SQS, CloudWatch and SNS usage may incur charges. Review current regional pricing.

## Scope and limitations

- One account and one Region; no organization-wide event bus or centralized security account.
- Does not create or configure CloudTrail itself; the relevant events must already be available.
- Does not create a queue consumer, Lambda function, ticketing integration or automated containment action.
- Does not disable users, revoke sessions, alter security groups or isolate compute resources.
- The event patterns are illustrative and require validation against real event samples.
- CI does not connect to AWS or test event delivery and DLQ behavior.
- No `terraform apply` has been run; the project is not deployed.
- This is not a complete incident response capability, SOC/SIEM, security audit or compliance certification.
