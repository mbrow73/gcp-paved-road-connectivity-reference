locals {
  safe_name        = substr(trim(replace(lower(var.name), "/[^a-z0-9-]/", "-"), "-"), 0, 15)
  safe_environment = substr(trim(replace(lower(var.deployment_context.environment), "/[^a-z0-9-]/", "-"), "-"), 0, 8)
  tag_hash = substr(sha1(join("|", [
    var.host_project_id,
    var.network,
    var.deployment_context.service_project_id,
    var.deployment_context.environment,
    var.service_type,
    var.name,
  ])), 0, 8)

  target_network_tag = "cs-egress-${var.service_type}-${local.safe_environment}-${local.safe_name}-${local.tag_hash}"

  normalized_intent = {
    for index, intent in var.connectivity : format("%03d", index) => {
      destination = strcontains(intent.destination_ip, "/") ? intent.destination_ip : "${intent.destination_ip}/32"
      port        = intent.port
      description = trimspace(intent.business_justification)
    }
  }
}

resource "google_compute_firewall" "allow_intent" {
  for_each = local.normalized_intent

  project     = var.host_project_id
  name        = substr("cs-allow-${local.tag_hash}-${each.key}", 0, 63)
  network     = var.network
  direction   = "EGRESS"
  priority    = 1000
  description = each.value.description

  destination_ranges = [each.value.destination]
  target_tags        = [local.target_network_tag]

  allow {
    protocol = "tcp"
    ports    = [tostring(each.value.port)]
  }
}

resource "google_compute_firewall" "deny_unapproved_egress" {
  project     = var.host_project_id
  name        = substr("cs-deny-${local.tag_hash}", 0, 63)
  network     = var.network
  direction   = "EGRESS"
  priority    = 2000
  description = "Deny egress not approved through the Cloud Security connectivity contract"

  destination_ranges = ["0.0.0.0/0"]
  target_tags        = [local.target_network_tag]

  deny {
    protocol = "all"
  }
}
