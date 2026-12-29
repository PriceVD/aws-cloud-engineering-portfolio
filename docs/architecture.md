# Architecture Overview

## Purpose

The AWS lab is used to explore infrastructure operations and integration patterns across compute, networking, identity, storage and end-user computing. This document presents a sanitized logical view rather than a deployable environment specification.

## Logical components

The lab work has included the following technology areas:

- **Network foundation:** Amazon VPC networking, subnet and route design, security groups, and connectivity between network segments.
- **Compute and directory services:** Amazon EC2 instances supporting Windows infrastructure and Microsoft Active Directory-related integrations.
- **Identity integration:** AWS Directory Service components and directory-based authentication flows.
- **End-user computing:** Amazon WorkSpaces and Amazon AppStream 2.0.
- **File storage:** Amazon FSx for Windows File Server and FSx for NetApp ONTAP.
- **Authentication extension:** investigation of multi-factor authentication integration patterns, including RADIUS-based components.
- **Operations and observability:** diagnostic collection, service health review, and troubleshooting across infrastructure layers.

## Conceptual view

```mermaid
flowchart TB
    Users[End users and administrators]
    AWS[AWS environment]
    Network[VPC networking and security controls]
    Compute[EC2-based Windows infrastructure]
    Identity[Directory and identity integration]
    EUC[WorkSpaces and AppStream 2.0]
    Storage[FSx file storage]
    Ops[Monitoring and troubleshooting]

    Users --> EUC
    AWS --> Network
    Network --> Compute
    Compute --> Identity
    EUC --> Identity
    EUC --> Storage
    Network --> Ops
    Compute --> Ops
    Identity --> Ops
    Storage --> Ops
```

The diagram is conceptual. It is not a deployment topology, does not represent every route or dependency, and intentionally omits resource identifiers, addresses, internal hostnames and account-specific details.

## Regional scope

Lab activities have involved AWS environments in the Cape Town (`af-south-1`) and Ireland (`eu-west-1`) Regions. The presence of resources in more than one Region should not be read as proof that every cross-region application path has been validated end to end.

## Design and validation boundaries

- The lab includes console-configured AWS resources and service integrations.
- Terraform examples are maintained as a separate IaC workstream.
- Terraform plans have been reviewed but not applied.
- Connectivity statements are limited to the paths and behaviours actually investigated; no blanket claim of full bidirectional or application-level connectivity is made.
- The diagram is deliberately high-level and should not be used as an implementation runbook.

## What this demonstrates

The architecture work demonstrates familiarity with the relationships between networking, compute, directory services, end-user computing and file storage, as well as the importance of recording assumptions and validation boundaries.
