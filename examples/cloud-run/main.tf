provider "google" {
  project = "example-service-project"
  region  = "us-central1"
}

# This wiring belongs inside the Cloud Enterprise Architecture Cloud Run module.
module "connectivity" {
  source = "../../modules/netsec-connectivity"

  name            = "payments-api"
  host_project_id = "example-shared-vpc-host"
  network         = "projects/example-shared-vpc-host/global/networks/intranet"
  service_type    = "cloud-run"

  deployment_context = {
    service_project_id    = "example-service-project"
    environment           = "e1"
    carid                 = "600001725"
    provisioner_repo      = "paved-road-cloud-run"
    provisioner_workspace = "600001725-e1-cloud-run-example-service-project"
  }

  connectivity = [
    {
      destination_ip         = "10.11.30.0/28"
      port                   = 8443
      business_justification = "Call the approved internal payments API endpoint pool."
    }
  ]
}

resource "google_cloud_run_v2_service" "example" {
  project  = "example-service-project"
  name     = "payments-api"
  location = "us-central1"

  deletion_protection = false

  template {
    containers {
      image = "us-docker.pkg.dev/cloudrun/container/hello"
    }

    vpc_access {
      egress = "ALL_TRAFFIC"

      network_interfaces {
        network    = "projects/example-shared-vpc-host/global/networks/intranet"
        subnetwork = "projects/example-shared-vpc-host/regions/us-central1/subnetworks/serverless-e1"
        tags       = [module.connectivity.target_network_tag]
      }
    }
  }
}

