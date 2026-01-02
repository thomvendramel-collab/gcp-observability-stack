# Alert Policy para alta latência em load balancers
resource "google_monitoring_alert_policy" "high_latency" {
  display_name = "High Latency Alert - Load Balancer"
  combiner     = "OR"
  enabled      = true

  conditions {
    display_name = "High Latency Condition"
    
    condition_threshold {
      filter          = "resource.type=\"http_load_balancer\" AND metric.type=\"loadbalancing.googleapis.com/https/total_latency\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.latency_threshold_ms

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_MEAN"
        cross_series_reducer = "REDUCE_MEAN"
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.email.id
  ]

  alert_strategy {
    auto_close = "1800s"
    
    notification_rate_limit {
      period = "300s"
    }
  }

  documentation {
    content   = "A latência do load balancer está acima do threshold configurado. Verifique a saúde dos backends e considere escalar recursos."
    mime_type = "text/markdown"
  }
}

# Alert Policy para alta taxa de erro
resource "google_monitoring_alert_policy" "high_error_rate" {
  display_name = "High Error Rate Alert"
  combiner     = "OR"
  enabled      = true

  conditions {
    display_name = "High Error Rate Condition"
    
    condition_threshold {
      filter          = "resource.type=\"http_load_balancer\" AND metric.type=\"loadbalancing.googleapis.com/https/request_count\" AND metric.labels.response_code_class=\"5xx\""
      duration        = "300s"
      comparison      = "COMPARISON_GT"
      threshold_value = var.error_rate_threshold

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_RATE"
        cross_series_reducer = "REDUCE_SUM"
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.email.id
  ]

  alert_strategy {
    auto_close = "1800s"
    
    notification_rate_limit {
      period = "300s"
    }
  }

  documentation {
    content   = "A taxa de erros 5xx está acima do threshold. Investigar causas raiz e verificar saúde dos serviços backend."
    mime_type = "text/markdown"
  }
}

# Alert Policy para disponibilidade (uptime check)
resource "google_monitoring_alert_policy" "uptime_check_failed" {
  display_name = "Uptime Check Failed"
  combiner     = "OR"
  enabled      = true

  conditions {
    display_name = "Uptime Check Failure"
    
    condition_threshold {
      filter          = "resource.type=\"uptime_url\" AND metric.type=\"monitoring.googleapis.com/uptime_check/check_passed\""
      duration        = "60s"
      comparison      = "COMPARISON_EQ"
      threshold_value = 0

      aggregations {
        alignment_period     = "60s"
        per_series_aligner   = "ALIGN_NEXT_OLDER"
        cross_series_reducer = "REDUCE_COUNT_FALSE"
      }
    }
  }

  notification_channels = [
    google_monitoring_notification_channel.email.id
  ]

  alert_strategy {
    auto_close = "600s"
    
    notification_rate_limit {
      period = "300s"
    }
  }

  documentation {
    content   = "O uptime check falhou. O serviço pode estar indisponível. Verificar status do serviço e health checks."
    mime_type = "text/markdown"
  }
}

# SLO para disponibilidade (apenas se service_id for fornecido)
resource "google_monitoring_slo" "availability_slo" {
  count = var.service_id != "" ? 1 : 0
  
  service      = var.service_id
  slo_id       = "availability-slo"
  display_name = "Availability SLO - 99.9%"

  goal            = 0.999
  calendar_period = "DAY"
  
  basic_sli {
    availability {
    }
  }

  depends_on = [google_monitoring_uptime_check_config.http_check]
}

