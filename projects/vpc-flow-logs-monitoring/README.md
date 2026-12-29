# VPC Flow Logs and Network Monitoring

## Objective

Demonstrate network-traffic visibility for an existing VPC by delivering VPC Flow Logs to CloudWatch Logs, extracting rejected traffic into a metric, and creating a CloudWatch alarm with an SNS action.

This is a plan-only example. It does not create a VPC and has **not been applied** to an AWS account.

## Architecture

1. Enable VPC Flow Logs for all accepted and rejected traffic in a supplied VPC.
2. Deliver records to a dedicated CloudWatch Logs group.
3. Grant the VPC Flow Logs service only the log-delivery permissions needed for that log group.
4. Extract rejected flow-log records into a CloudWatch metric.
5. Alarm when the rejected-record count reaches the configured threshold.
6. Publish alarm actions to an SNS topic. No email or other subscription is created.

## Resources

- CloudWatch Logs group with configurable retention.
- IAM role and inline policy for VPC Flow Logs delivery.
- VPC Flow Log configured for all traffic and 60-second aggregation.
- CloudWatch Logs metric filter and metric alarm.
- SNS topic for alarm actions.

## Configuration

- Region defaults to af-south-1.
- `vpc_id` is an illustrative value and must be replaced with the existing VPC ID.
- Log retention defaults to 90 days.
- Rejected-traffic alarm threshold defaults to one matching record in a five-minute period.

## Validation

From the repository root:

~~~powershell
terraform -chdir=projects/vpc-flow-logs-monitoring fmt -check
terraform -chdir=projects/vpc-flow-logs-monitoring init
terraform -chdir=projects/vpc-flow-logs-monitoring validate
terraform -chdir=projects/vpc-flow-logs-monitoring plan
~~~

The GitHub Actions workflow runs formatting, provider initialization, validation and an offline plan. It skips live AWS credential/account checks in CI.

## Security and operational considerations

- Flow Logs can contain sensitive network metadata such as source/destination addresses, ports and traffic volume. Restrict log access and apply an approved retention policy.
- Flow Logs are not packet capture and do not expose payload contents.
- Delivery and metric-filter processing are not instantaneous; use the alarm as a signal for investigation, not as proof of an attack.
- Rejected traffic can be normal. Tune thresholds and add context before treating an alarm as an incident.
- CloudWatch Logs ingestion, storage, metric filters, alarms and SNS may incur charges. Estimate costs using expected traffic volume and current regional pricing.
- No SNS subscription is configured, so no external notification destination receives messages until one is deliberately added.

## Scope and limitations

- Monitors one existing VPC in one Region.
- Does not create VPCs, subnets, security groups, network ACLs or endpoints.
- Does not create dashboards, anomaly detection, automated remediation or packet inspection.
- Uses the default VPC Flow Logs record format and a metric filter for REJECT records.
- No live traffic was generated or inspected by CI.
- No `terraform apply` has been run; the project is not deployed.
- This is not a full network detection and response system, security audit or compliance certification.
