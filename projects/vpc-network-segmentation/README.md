# VPC Network Security and Segmentation

## Objective

Demonstrate a segmented AWS VPC foundation using Terraform. The design separates internet-facing ingress, application workloads, and data workloads into distinct subnet tiers, with security-group rules that permit only the required tier-to-tier traffic.

This repository contains example Terraform source code. It is not a deployed environment or a production-ready network module.

## Architecture

- One VPC with DNS support and DNS hostnames enabled.
- Two public subnets across two configured Availability Zones for internet-facing ingress components.
- Two private application subnets with no direct internet route.
- Two isolated data subnets with no default route to the internet.
- An internet gateway and public route table used only by the public subnets.
- Separate route tables for the application and data tiers, with no NAT gateway or internet-gateway default route.
- Three security groups representing ingress, application, and data tiers.

### Traffic policy

| Source | Destination | Protocol / port | Purpose |
|---|---|---:|---|
| Approved ingress CIDRs | Ingress security group | TCP 443 | HTTPS entry |
| Ingress security group | Application security group | TCP 8080 | Forward application traffic |
| Application security group | Data security group | TCP 5432 | PostgreSQL example |
| Other tier-to-tier paths | — | — | Not permitted by the defined ingress rules |

Security groups are stateful. The example also restricts egress to the next tier rather than leaving the default allow-all egress rule in place.

## Repository layout

- `main.tf` — VPC, subnets, route tables, internet gateway, security groups and scoped rules.
- `variables.tf` — configurable CIDRs, Availability Zones, ports and tags.
- `outputs.tf` — identifiers useful for reviewing the planned network.
- `terraform.tfvars.example` — example input values only.

## Prerequisites

- Terraform 1.5 or later.
- AWS provider 5.x or later.
- AWS credentials configured locally.
- An AWS region with at least two available Availability Zones.
- Review and replace the example CIDRs and ingress allowlist for your environment.

## Validate locally

From this directory:

```powershell
terraform fmt -check
terraform init
terraform validate
terraform plan
```

Copy `terraform.tfvars.example` to `terraform.tfvars` and adjust values before planning. The repository-level `.gitignore` excludes local `.tfvars`, Terraform state, plan files and the local provider working directory. Do not commit credentials, state files, or real environment details.

## Security review

- Public exposure is confined to the ingress tier and the configured HTTPS source CIDRs.
- Application ingress accepts TCP 8080 only from the ingress security group.
- Data ingress accepts TCP 5432 only from the application security group.
- Egress is explicitly scoped from ingress to application and from application to data. The data security group has no independently initiated egress rule.
- Application and data route tables do not provide a default route to the internet.
- The design does not create NAT gateways, compute instances, load balancers, databases, VPC endpoints, flow logs, or network ACL customizations.
- The public subnets are suitable as a placement tier for an internet-facing load balancer, but no load balancer is created by this example.

## Limitations and implementation boundaries

- No `terraform apply` is claimed or performed as part of this source-code project.
- No AWS resources are created by publishing this repository.
- This is a learning example, not a production-ready module or a complete security assessment.
- Security-group rules do not replace application authentication, TLS certificate management, host firewalls, logging, monitoring, or data-layer controls.
- The example uses a PostgreSQL port to demonstrate a data-tier boundary; it does not create a database.
- Subnet CIDRs and Availability Zones must be reviewed for the target account and region. Availability Zone names can map differently between AWS accounts.
- There is no NAT gateway by design. Private workloads will not have general outbound internet access; required AWS service access should be designed deliberately, for example with suitable VPC endpoints.
- Default network ACL behavior is unchanged. The security groups provide the explicit tier-level controls in this example.

## What this demonstrates

This project demonstrates infrastructure-as-code design for network segmentation, controlled ingress, security-group referencing, route-table separation, and explicit implementation boundaries. It should be described as a validated Terraform example only after local validation has been completed.
