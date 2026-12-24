provider "elasticstack" {
  kibana {
    endpoints = [var.kibana_url]
    username  = var.elastic_username
    password  = var.elastic_password
  }
}
