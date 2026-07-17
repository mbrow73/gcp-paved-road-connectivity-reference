variable "name" {
  description = "Workload name used to build the generated network tag and firewall rule names."
  type        = string
}

variable "host_project_id" {
  description = "Shared VPC host project where the firewall rules are created."
  type        = string
}

variable "network" {
  description = "Shared VPC network name or self link."
  type        = string
}

variable "service_type" {
  description = "Service name fixed by the EA parent module."
  type        = string

  validation {
    condition     = contains(["compute-engine", "cloud-run"], var.service_type)
    error_message = "service_type must be compute-engine or cloud-run."
  }
}

variable "deployment_context" {
  description = "Deployment context supplied by the EA parent module."
  type = object({
    service_project_id    = string
    environment           = string
    carid                 = string
    provisioner_repo      = string
    provisioner_workspace = string
  })
}

variable "connectivity" {
  description = "Requested destination, port, and business reason. Sentinel makes the allow or deny decision."
  type = list(object({
    destination_ip         = string
    port                   = number
    business_justification = string
  }))

  validation {
    condition = alltrue([
      for intent in var.connectivity :
      can(cidrhost(strcontains(intent.destination_ip, "/") ? intent.destination_ip : "${intent.destination_ip}/32", 0))
    ])
    error_message = "Every destination_ip must be a valid IPv4 address or CIDR."
  }

  validation {
    condition     = alltrue([for intent in var.connectivity : intent.port >= 1 && intent.port <= 65535 && floor(intent.port) == intent.port])
    error_message = "Every port must be an integer from 1 through 65535."
  }

  validation {
    condition     = alltrue([for intent in var.connectivity : length(trimspace(intent.business_justification)) >= 10 && length(intent.business_justification) <= 255])
    error_message = "Every business_justification must be 10-255 characters."
  }
}

