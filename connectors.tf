resource "elasticstack_kibana_action_connector" "alert_index" {
  connector_id      = "5f23c040-58c2-41ff-bd0b-e7ace6859336"
  name              = "Alert notifications index (${var.env})"
  connector_type_id = ".index"

  config = jsonencode({
    index              = "alert-notifications-${var.env}"
    refresh            = true
    executionTimeField = "@timestamp"
  })
}
