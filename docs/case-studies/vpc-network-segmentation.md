# Case Study: Designing a Segmented VPC with Terraform

## Summary

This case study explains the design decisions behind the [VPC network segmentation project](../../projects/vpc-network-segmentation/README.md). The goal was to model clear network trust boundaries for an internet-facing entry tier, private application workloads and isolated data workloads, while keeping the example small enough to review.

This is a Terraform design exercise. The configuration was formatted, validated and plan-reviewed in the project workflow, but **it has not been applied to AWS**. No live workloads or connectivity tests are claimed.

## Design problem

A flat network makes it harder to express which workload tiers should communicate and why. The example uses three subnet tiers across two configured Availability Zones:

- **Public ingress:** two subnets intended for an internet-facing entry component.
- **Private application:** two subnets with no default internet route.
- **Isolated data:** two subnets with no default internet route.

The project creates the VPC, six subnets, an internet gateway, route tables and associations, and tier-specific security groups. It does not create a load balancer, application instances, database, NAT gateways or VPC endpoints.

## Architecture and traffic policy

```mermaid
flowchart TB
    Internet["Approved external sources"]
    subgraph VPC["Example VPC"]
        subgraph PUBLIC["Public ingress subnets - two AZs"]
            Ingress["Ingress security group<br/>TCP 443"]
        end
        subgraph APP["Private application subnets - two AZs"]
            App["Application security group<br/>TCP 8080"]
        end
        subgraph DATA["Isolated data subnets - two AZs"]
            DB["Data security group<br/>TCP 5432"]
        end
    end
    Internet -->|"HTTPS 443 from allowlisted CIDRs"| Ingress
    Ingress -->|"TCP 8080"| App
    App -->|"TCP 5432"| DB
```

The diagram describes the intended traffic policy, not running resources or proven application connectivity.

| Flow | Rule design | Reason |
|---|---|---|
| Approved CIDRs → ingress | TCP 443 | Limit entry to configured source ranges. |
| Ingress SG → application SG | TCP 8080 | Reference the source security group rather than a broad CIDR. |
| Application SG → data SG | TCP 5432 | Permit only the example application-to-database path. |
| Other tier-to-tier ingress | Not defined | Avoid adding unnecessary inbound paths. |

Security groups are stateful. Egress is explicitly scoped to the next tier for the two intended flows; the data security group has no independently initiated egress rule in the example.

## Engineering decisions

### Separate route tables by tier

The public route table has the default route to the internet gateway. The application and data route tables do not have a default internet route, and the project intentionally creates no NAT gateways.

**Trade-off:** This keeps the example's private tiers from having general outbound IPv4 internet access. It also means a future workload that needs AWS APIs, package repositories or updates will need an explicitly designed path, such as appropriate VPC endpoints or controlled egress.

### Reference security groups between tiers

The application ingress rule references the ingress security group, and the data ingress rule references the application security group. This expresses workload-tier relationships more clearly than allowing broad subnet CIDRs.

**Trade-off:** The referenced security groups must be attached to the intended resources in a future deployment. This project creates no compute or database resources, so runtime behavior is not demonstrated.

### Validate CIDR relationships

The Terraform configuration checks that each subnet CIDR is valid, that exactly two subnets are provided per tier, that all subnet ranges fit within the VPC range, and that subnet ranges do not overlap.

**Why it matters:** Input validation catches common address-plan errors before a plan is considered for deployment.

### Avoid automatic public IPv4 assignment

All six subnets set `map_public_ip_on_launch = false`. This avoids automatically assigning public IPv4 addresses to instances launched in those subnets.

**Important distinction:** A subnet's public/private classification is also determined by its routing and attached resources. Disabling automatic public IP assignment does not by itself make a subnet private.

## Validation evidence

The project workflow checks Terraform formatting, initializes providers, validates configuration and generates an offline plan. The recorded plan contained 26 proposed creates, zero changes and zero destroys.

These results demonstrate that Terraform could construct a plan from the supplied example inputs. They do not prove that AWS accepted the resources, that the network was deployed, or that any application path worked.

## Limitations and next steps

Before adapting the design to a real environment:

1. Replace illustrative CIDRs and the example ingress allowlist with approved network ranges.
2. Confirm Availability Zone choices and address-plan compatibility in the target account.
3. Identify required AWS service and external dependencies for private workloads.
4. Add only the necessary VPC endpoints or controlled egress paths.
5. Add network logging and monitoring where required, then define retention and access controls.
6. Attach representative workloads and validate the intended and prohibited paths in a controlled environment.
7. Review host firewalls, application authentication, TLS, database controls and operational monitoring; security groups are only one layer.

## What this demonstrates

This project demonstrates how to translate a simple three-tier network policy into Terraform resources, express trust relationships with security-group references, constrain egress, validate address-plan inputs and document trade-offs. It does not claim a production network, a penetration test or a completed security assessment.
