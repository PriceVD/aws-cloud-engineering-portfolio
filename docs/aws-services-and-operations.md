# AWS Services and Operations

## Scope

My cloud engineering and support experience includes troubleshooting AWS services, Windows-based workloads, networking, identity, storage and end-user computing. I am particularly interested in the security of cloud infrastructure: access control, network boundaries, authentication, monitoring and secure configuration.

The examples below describe areas of technical exposure and investigation; they are not intended to imply equal depth in every service or ownership of a dedicated security engineering function.

## Service areas

| Area | Services and technologies | Example engineering focus |
|---|---|---|
| Compute | Amazon EC2 | Instance configuration, Windows workloads, connectivity and operating-system troubleshooting |
| Networking | Amazon VPC | Routing, subnet design, security groups, DNS, network boundaries and connectivity analysis |
| End-user computing | Amazon WorkSpaces | Desktop connectivity, session and client behaviour, directory integration |
| Application streaming | Amazon AppStream 2.0 | Fleet and stack behaviour, application delivery, authentication and SAML-related investigation |
| Storage | Amazon FSx for Windows File Server; FSx for NetApp ONTAP | File-system access, connectivity, performance symptoms and directory integration |
| Identity | AWS IAM; AWS Directory Service; Microsoft Active Directory | Authentication, authorization, directory connectivity, permissions and access troubleshooting |
| Monitoring and application services | Amazon CloudWatch, AWS Lambda, Amazon CloudFront, Amazon SNS | Service configuration, logs, metrics, event behaviour and troubleshooting context |
| Data services | Amazon S3, Amazon RDS | Service-level configuration and customer issue investigation |
| Security technologies and controls | Firewalls, IDS/IPS, DDoS protection, HSMs and PCI-related environments | Security-focused operational exposure, infrastructure protection concepts and control considerations |

## Security considerations in cloud operations

Security is relevant throughout infrastructure operations, not only during a formal security review. Areas I consider include:

- **Identity and access:** use least-privilege principles, review permissions and distinguish administrative access from workload access.
- **Network security:** understand routing and trust boundaries, review inbound and outbound rules, and avoid unnecessary exposure.
- **Authentication:** investigate identity dependencies and consider recovery paths when authentication components are unavailable.
- **Monitoring:** use logs, metrics and alerts to support investigation; do not interpret missing telemetry as proof of healthy operation.
- **Configuration and change control:** review infrastructure changes and Terraform plans before deployment, and keep secrets out of source control.
- **Security validation:** use static analysis as one source of evidence while recognizing that findings need contextual review and remediation.

## Operational problem-solving method

A structured investigation helps avoid treating symptoms as root causes. My general workflow is:

1. **Clarify impact:** identify affected users, resources, scope, start time and business impact.
2. **Establish expected behaviour:** confirm the intended architecture, configuration and recent changes.
3. **Collect evidence:** review relevant logs, metrics, service events, configuration and diagnostic output.
4. **Isolate the layer:** distinguish client, operating system, identity, network, storage and AWS service symptoms.
5. **Test hypotheses:** use targeted checks to confirm or eliminate likely causes.
6. **Explain findings:** document the evidence, root cause or remaining uncertainty, and recommended remediation.
7. **Validate recovery:** where possible, confirm the service behaviour after remediation and record any follow-up actions.

## Support and communication

My support work includes both first-line and second-line responsibilities: handling incoming technical issues as well as investigating escalated cases that require deeper analysis. Clear customer communication is part of the engineering process, including explaining what has been checked, what the evidence indicates, and what action is recommended.

## Areas of continuing development

I continue to develop practical depth in cloud security, cloud architecture, automation, Terraform, security analysis and repeatable operational practices. This portfolio is intended to show the reasoning and documentation behind that development, not to overstate production ownership or deployment experience.
