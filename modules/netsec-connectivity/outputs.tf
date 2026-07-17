output "target_network_tag" {
  description = "Network tag the EA parent module attaches to the workload."
  value       = local.target_network_tag
}

output "allow_firewall_rule_names" {
  description = "Names of the generated allow rules in the Shared VPC host project."
  value       = [for rule in google_compute_firewall.allow_intent : rule.name]
}

output "deny_firewall_rule_name" {
  description = "Name of the generated deny-all rule for the workload tag."
  value       = google_compute_firewall.deny_unapproved_egress.name
}

output "policy_metadata" {
  value = {
    contract_version   = "1"
    service_type       = var.service_type
    environment        = var.deployment_context.environment
    host_project_id    = var.host_project_id
    service_project_id = var.deployment_context.service_project_id
    network_tag        = local.target_network_tag
    intent             = values(local.normalized_intent)
  }
}

