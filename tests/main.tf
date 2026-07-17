terraform {
  required_version = ">= 1.7.0"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 6.0, < 8.0"
    }
  }
}

provider "google" {
  project = "example-service-project"
  region  = "us-central1"
}

module "connectivity" {
  source = "../modules/netsec-connectivity"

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

