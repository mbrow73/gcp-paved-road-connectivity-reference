# GCP Paved Road Connectivity Guardrail

This repo applies the same connectivity contract used for AWS to workloads on a GCP Shared VPC.

The flow:

```text
developer asks for destination IP/CIDR + port + business reason
        |
Cloud Enterprise Architecture service module supplies the account context
        |
Cloud Security module creates Shared VPC egress rules and returns a network tag
        |
EA applies the tag to the Compute Engine or Cloud Run workload
        |
Sentinel checks the module, tag assignment, environment, destination, and port
```

## What changes from AWS

AWS security groups have implicit deny egress once the default rule is removed. GCP has an implied allow egress rule. Creating only specific GCP allow rules does not restrict anything.

This module creates:

- one allow rule per requested destination and port at priority `1000`;
- one deny-all egress rule for the generated network tag at priority `2000`.

Lower numbers have higher priority in GCP, so an approved allow wins before the deny. Traffic that does not match an approved allow reaches the deny rule.

The firewall rules live in the Shared VPC host project. The Compute Engine or Cloud Run workload lives in a service project and receives the generated network tag from its parent module.

## What the developer provides

```hcl
connectivity = [
  {
    destination_ip         = "10.11.20.44"
    port                   = 1023
    business_justification = "Send application telemetry to the approved E1 collector."
  }
]
```

The developer does not control the network tag, service type, environment, protocol, firewall priority, host project, or Shared VPC network.

## Repo layout

- `modules/netsec-connectivity`: the Cloud Security Terraform module.
- `examples/compute-engine`: EA wiring for a Compute Engine parent module.
- `examples/cloud-run`: EA wiring for Cloud Run using Direct VPC egress.
- `SENTINEL_REQUIREMENTS.md`: what Cloud Security needs to enforce.
- `WORK_HANDOFF.md`: ownership, module inputs, outputs, and remaining dependencies.
- `tests`: Terraform module tests.

## Run the tests

```bash
terraform fmt -recursive -check
terraform -chdir=tests init -backend=false
terraform -chdir=tests validate
terraform -chdir=tests test
```

## GCP docs used

- [Shared VPC](https://cloud.google.com/vpc/docs/shared-vpc)
- [VPC firewall rule fields and priorities](https://registry.terraform.io/providers/hashicorp/google/latest/docs/resources/compute_firewall)
- [Cloud Run Direct VPC egress and network tags](https://cloud.google.com/run/docs/configuring/vpc-direct-vpc)
