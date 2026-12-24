resource "elasticstack_kibana_data_view" "logs" {
  override = true

  data_view = {
    id              = "logs-filebeat"
    name            = "Logs - filebeat (${var.env})"
    title           = "filebeat-*"
    time_field_name = "@timestamp"
  }
}
