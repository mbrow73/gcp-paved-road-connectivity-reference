provider "google" {
  project = "example-service-project"
  region  = "us-central1"
}

# This wiring belongs inside the Cloud Enterprise Architecture Compute Engine module.
module "connectivity" {
  source = "../../modules/netsec-connectivity"

  name            = "payments-worker"
  host_project_id = "example-shared-vpc-host"
  network         = "projects/example-shared-vpc-host/global/networks/intranet"
  service_type    = "compute-engine"

  deployment_context = {
    service_project_id    = "example-service-project"
    environment           = "e1"
    carid                 = "600001725"
    provisioner_repo      = "paved-road-compute-engine"
    provisioner_workspace = "600001725-e1-compute-example-service-project"
  }

  connectivity = [
    {
      destination_ip         = "10.11.20.44"
      port                   = 1023
      business_justification = "Send application telemetry to the approved E1 collector."
    }
  ]
}

resource "google_compute_instance" "example" {
  project      = "example-service-project"
  name         = "payments-worker"
  machine_type = "e2-medium"
  zone         = "us-central1-a"

  tags = concat(
    ["account-vended-baseline"],
    [module.connectivity.target_network_tag],
  )

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
    }
  }

  network_interface {
    subnetwork = "projects/example-shared-vpc-host/regions/us-central1/subnetworks/app-e1"
  }
}

