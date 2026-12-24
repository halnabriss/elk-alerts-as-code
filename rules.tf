resource "elasticstack_kibana_alerting_rule" "orders_api_error_count" {
  rule_id      = "orders-api-error-count"
  name         = "orders-api - high error count"
  consumer     = "apm"
  rule_type_id = "apm.error_rate"
  interval     = "1m"
  enabled      = true
  tags         = ["orders-api", "managed-by-terraform"]

  params = jsonencode({
    serviceName = "orders-api"
    environment = var.apm_environment
    threshold   = 10
    windowSize  = 5
    windowUnit  = "m"
  })

  actions {
    id    = elasticstack_kibana_action_connector.alert_index.connector_id
    group = "threshold_met"

    params = jsonencode({
      documents = [{
        rule        = "{{rule.name}}"
        service     = "{{context.serviceName}}"
        environment = "{{context.environment}}"
        error_count = "{{context.triggerValue}}"
        threshold   = "{{context.threshold}}"
        reason      = "{{context.reason}}"
      }]
    })

    frequency {
      summary     = false
      notify_when = "onActionGroupChange"
    }
  }
}
