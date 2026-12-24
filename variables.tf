variable "env" {
  type        = string
  description = "Environment name: dev or prod"

  validation {
    condition     = contains(["dev", "prod"], var.env)
    error_message = "env must be dev or prod."
  }
}

variable "apm_environment" {
  type        = string
  description = "The service.environment value the APM agents send in this environment (dev / production)"
}

variable "kibana_url" {
  type        = string
  description = "Kibana base URL for this environment"
}

variable "elastic_username" {
  type        = string
  description = "User Terraform logs in with"
  default     = "elastic"
}

variable "elastic_password" {
  type        = string
  description = "Password for elastic_username (set via TF_VAR_elastic_password, never in a file)"
  sensitive   = true
}
