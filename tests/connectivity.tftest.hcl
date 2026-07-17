mock_provider "google" {}

run "builds_shared_vpc_connectivity_contract" {
  command = plan

  assert {
    condition     = startswith(module.connectivity.target_network_tag, "cs-egress-compute-engine-e1-")
    error_message = "The network tag must include the service and environment classification."
  }

  assert {
    condition     = length(module.connectivity.target_network_tag) <= 63
    error_message = "The generated network tag must fit the GCP network tag limit."
  }

  assert {
    condition     = length(module.connectivity.allow_firewall_rule_names) == 1
    error_message = "One allow rule should be created for one intent entry."
  }

  assert {
    condition     = module.connectivity.policy_metadata.intent[0].destination == "10.11.20.44/32"
    error_message = "A specific IPv4 destination must normalize to /32."
  }
}

