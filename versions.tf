terraform {
  required_version = ">= 1.7"

  required_providers {
    elasticstack = {
      source  = "elastic/elasticstack"
      version = "~> 0.18"
    }
  }
}
