# Security Design Review Observations

## Purpose and evidence boundary

This document records design-review observations from reading the Terraform examples and their documented scope. These are **not live AWS findings**, GuardDuty detections, vulnerability-scan results or incidents. The projects have not been applied to AWS, and CI uses offline validation and planning.

The priorities below are qualitative engineering review priorities. They are not AWS Security Hub severity values or evidence that a control is currently failing in a deployed account.

## Observations

### 1. Monitoring topics need an approved delivery destination

**Review priority: High before operational reliance**

The CloudTrail, GuardDuty, Security Hub, VPC Flow Logs and incident-response examples create SNS topics, but do not configure subscriptions. The Terraform design can route an alarm or event to a topic, but no operator or external system receives a notification until an approved subscription is added and confirmed.

**Why it matters:** A configured alarm destination is not the same as a working notification path. An unobserved alert can delay investigation.

**Recommended next step:** Select an approved destination (for example, a monitored operations mailbox or incident-management integration), restrict who can subscribe, confirm the subscription and test end-to-end delivery in a controlled account.

**Evidence boundary:** This is a documented project limitation, not a claim that a real alert was missed.

### 2. CloudTrail data-event coverage is outside the current example

**Review priority: Medium; raise according to data sensitivity**

The CloudTrail project enables multi-Region management-event logging, but does not configure data events for S3 object activity or Lambda function activity.

**Why it matters:** Management events record control-plane activity, while data events can provide visibility into selected resource-level operations. Without relevant data-event selectors, activity such as object-level access may not be represented in this example's trail.

**Recommended next step:** Identify sensitive buckets and workloads, decide which data events are required, scope selectors to those resources, and assess the additional event volume and cost.

**Evidence boundary:** The README explicitly identifies data events as unconfigured. No claim is made that data access has occurred or gone undetected in a live account.

### 3. Private subnet egress must be designed around actual dependencies

**Review priority: Medium design consideration**

The VPC segmentation example intentionally gives the application and data route tables no default internet route and creates no NAT gateways or VPC endpoints.

**Why it matters:** This limits general outbound IPv4 internet access, but private workloads may still need access to AWS services, package repositories, update sources or other dependencies. A subnet being private does not by itself prove that every required service path is available or blocked.

**Recommended next step:** Inventory workload dependencies and add only the required egress paths, such as suitable VPC endpoints or a controlled egress design. Validate DNS, routing and security-group behavior for each required path.

**Evidence boundary:** The absence of NAT is an explicit design choice, not an accidental misconfiguration. The example creates no workloads and makes no claim of live connectivity testing.

### 4. Rejected Flow Logs records require context before escalation

**Review priority: Medium operational tuning**

The VPC Flow Logs example creates a metric filter and alarm for rejected traffic. The threshold is configurable and defaults to a low example value.

**Why it matters:** Rejected traffic can result from expected network behavior, health checks, stale clients or restrictive controls. A rejected-record alarm is a triage signal, not proof of malicious activity.

**Recommended next step:** Establish a baseline, tune thresholds and dimensions to the environment, correlate records with workload and change context, and document who investigates the alert.

**Evidence boundary:** CI did not generate or inspect live traffic. No real rejected-traffic event or attack is claimed.

### 5. KMS key administration should be separated from workload key use

**Review priority: Medium before production use**

The KMS example scopes workload cryptographic actions to the customer-managed key and does not grant key-administration actions to that workload. Its key policy nevertheless enables the owning account's IAM policies to delegate key use; a dedicated key-administrator model is not implemented.

**Why it matters:** Separating key administrators from key users reduces the risk that a workload identity can change the controls governing the key it uses.

**Recommended next step:** Define designated key-administrator and key-user roles, review key-policy delegation, monitor key-policy and grant changes, and test recovery and deletion procedures before using the pattern for sensitive data.

**Evidence boundary:** This is a review of the example's documented key-policy model, not evidence of an exposed or misused live KMS key.

## How to interpret these observations

- They are design-review notes derived from the public Terraform source and project documentation.
- They do not represent live AWS configuration assessments or security incidents.
- Priorities are recommendations for further engineering work, not formal risk ratings.
- Each recommendation must be validated against the target account, workload, business requirements and operating model before implementation.
- Terraform formatting, validation and offline plan success do not establish that runtime behavior or alert delivery has been tested.

## Next review areas

1. Validate notification delivery and alert ownership in a controlled environment.
2. Decide which CloudTrail data events are justified by data sensitivity and cost.
3. Map private-workload dependencies before adding network egress paths.
4. Tune Flow Logs alerting against representative traffic.
5. Define a separate KMS administration and workload-use model.

This document is an engineering design review, not a formal audit, penetration test, compliance attestation or guarantee of production security.
