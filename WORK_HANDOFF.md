# Work Handoff

This work is split between Cloud Security and Cloud Enterprise Architecture.

## Cloud Enterprise Architecture

Start with:

- `examples/compute-engine/main.tf`
- `examples/cloud-run/main.tf`
- `modules/netsec-connectivity/variables.tf`
- `modules/netsec-connectivity/outputs.tf`

### Inputs from EA

```hcl
module "connectivity" {
  source  = "<approved-private-registry-source>"
  version = "<approved-version>"

  name            = local.workload_name
  host_project_id = local.shared_vpc_host_project_id
  network         = local.shared_vpc_network
  service_type    = "compute-engine"

  deployment_context = {
    service_project_id    = local.service_project_id
    environment           = local.environment
    carid                 = local.carid
    provisioner_repo      = local.repository
    provisioner_workspace = terraform.workspace
  }

  connectivity = var.connectivity
}
```

EA provides:

- `name`: workload name.
- `host_project_id`: Shared VPC host project where firewall rules are created.
- `network`: Shared VPC network name or self link.
- `service_type`: fixed inside the parent module.
- `deployment_context.service_project_id`: project where the workload is created.
- `deployment_context.environment`: environment from project/workspace context.
- `deployment_context.carid`: CARID from application/project metadata.
- `deployment_context.provisioner_repo`: parent repository name.
- `deployment_context.provisioner_workspace`: Terraform workspace name.
- `connectivity`: developer destination, port, and business justification.

The connectivity module returns:

- `target_network_tag`: EA attaches this to the workload.
- `allow_firewall_rule_names`: generated allow rules in the host project.
- `deny_firewall_rule_name`: deny-all rule for the generated tag.
- `policy_metadata`: service, environment, projects, tag, and intent rendered by the module.

EA needs to:

- Pin the Cloud Security module version inside each parent service module.
- Fix `service_type` inside the parent module.
- Get the host project, service project, network, subnet, environment, and CARID from trusted context.
- Expose only the developer `connectivity` block.
- Attach the returned network tag to the workload.
- Prevent developers from supplying network tags through the parent module.
- Keep account-vended baseline tags separate from the generated connectivity tag.
- Provide tier-based destination CIDR and port requirements to Cloud Security as a table.

For Compute Engine, the parent adds the returned value to the instance or instance-template `tags` list.

For Cloud Run, the parent uses Direct VPC egress and adds the returned value to `template.vpc_access.network_interfaces.tags`. Cloud Run network tags are revision-level.

## Cloud Security

Start with:

- `SENTINEL_REQUIREMENTS.md`
- `modules/netsec-connectivity/main.tf`
- `modules/netsec-connectivity/outputs.tf`

Cloud Security needs to:

- Publish the connectivity module through the approved private registry.
- Review the CIDR/port table from Cloud Enterprise Architecture.
- Implement `SENTINEL_REQUIREMENTS.md` in the central policy repo.
- Verify the host project, service project, Shared VPC, service, environment, destination, port, priority, deny rule, module version, and network tag assignment.
- Fail closed when required values cannot be evaluated.
- Run the policy as hard-mandatory anywhere the parent modules can be used.

## GCP-specific dependencies

1. Authoritative project/workspace-to-environment mapping.
2. Authoritative service-project-to-Shared-VPC-host/network mapping.
3. Terraform identity with permission to create firewall rules in the host project while deploying workloads in service projects.
4. Approved allow and deny priorities that do not conflict with existing hierarchical policies or VPC firewall rules.
5. Private-registry source and version rules for the connectivity module.

## Cloud Run limitation

Cloud Run Direct VPC egress supports network tags, but Google documents firewall rule logging as unsupported for Direct VPC egress. Do not treat firewall rule logging as equivalent telemetry between Compute Engine and Cloud Run.

## First end-to-end milestone

Cloud Enterprise Architecture produces one Compute Engine plan and one Cloud Run plan using the module. Cloud Security verifies the firewall rules are in the Shared VPC host project, each workload receives only its generated tag, approved traffic matches the allow rule, and everything else reaches the tag-specific deny.

