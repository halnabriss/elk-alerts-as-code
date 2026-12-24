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

resource "elasticstack_kibana_alerting_rule" "payments_api_latency" {
  rule_id      = "fc360ce5-a0e7-4492-a2ba-01ee1f7d1c1a"
  name         = "payments-api - high latency"
  consumer     = "alerts"
  rule_type_id = "apm.transaction_duration"
  interval     = "1m"
  enabled      = true
  tags         = ["payments-api"]

  params = jsonencode({
    serviceName     = "payments-api"
    environment     = var.apm_environment
    transactionType = "request"
    aggregationType = "avg"
    threshold       = 500
    windowSize      = 5
    windowUnit      = "m"
    groupBy         = ["service.name", "service.environment", "transaction.type", "transaction.name"]
  })

  actions {
    id    = elasticstack_kibana_action_connector.alert_index.connector_id
    group = "threshold_met"

    params = jsonencode({
      documents = [{
        rule        = "{{rule.name}}"
        service     = "{{context.serviceName}}"
        environment = "{{context.environment}}"
        latency     = "{{context.triggerValue}}"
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

resource "elasticstack_kibana_alerting_rule" "orders_api_error_logs" {
  rule_id      = "1bcb0ed4-3f02-4fbf-ba5e-f84db3eb72b1"
  name         = "orders-api - error logs"
  consumer     = "alerts"
  rule_type_id = ".es-query"
  interval     = "1m"
  enabled      = true
  tags         = ["logs", "orders-api"]

  params = jsonencode({
    searchType = "searchSource"
    searchConfiguration = {
      index = elasticstack_kibana_data_view.logs.data_view.id
      query = {
        language = "kuery"
        query    = "container.name : *orders-api* and app.LogLevel : \"Error\""
      }
    }
    timeField                  = "@timestamp"
    timeWindowSize             = 5
    timeWindowUnit             = "m"
    aggType                    = "count"
    groupBy                    = "all"
    thresholdComparator        = ">"
    threshold                  = [30]
    size                       = 100
    excludeHitsFromPreviousRun = false
  })

  actions {
    id    = elasticstack_kibana_action_connector.alert_index.connector_id
    group = "query matched"

    params = jsonencode({
      documents = [{
        rule       = "{{rule.name}}"
        title      = "{{context.title}}"
        message    = "{{context.message}}"
        error_logs = "{{context.value}}"
        conditions = "{{context.conditions}}"
      }]
    })

    frequency {
      summary     = false
      notify_when = "onActionGroupChange"
    }
  }
}
