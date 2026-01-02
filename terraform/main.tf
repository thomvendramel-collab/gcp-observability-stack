terraform {
  required_version = ">= 1.0"
  
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}

# BigQuery Dataset para exportação de logs
resource "google_bigquery_dataset" "logs_dataset" {
  dataset_id    = "monitoring_logs"
  friendly_name = "Monitoring Logs Dataset"
  description   = "Dataset para armazenar logs exportados do Cloud Logging para análise histórica"
  location      = var.region

  labels = {
    environment = var.environment
    managed_by  = "terraform"
    purpose     = "observability"
  }

  # Retenção de dados por 90 dias
  default_table_expiration_ms = 7776000000
}

# Log Sink para exportar logs de erro para BigQuery
resource "google_logging_project_sink" "bigquery_sink" {
  name        = "bigquery-logs-sink"
  destination = "bigquery.googleapis.com/projects/${var.project_id}/datasets/${google_bigquery_dataset.logs_dataset.dataset_id}"

  filter = var.log_filter

  unique_writer_identity = true

  description = "Exporta logs filtrados para BigQuery para análise"
}

# IAM binding para permitir que o sink escreva no BigQuery
resource "google_project_iam_member" "log_writer" {
  project = var.project_id
  role    = "roles/bigquery.dataEditor"
  member  = google_logging_project_sink.bigquery_sink.writer_identity
}

# Notification Channel para alertas via email
resource "google_monitoring_notification_channel" "email" {
  display_name = "Email Notifications - ${var.environment}"
  type         = "email"
  
  labels = {
    email_address = var.alert_email
  }

  description = "Canal de notificação por email para alertas críticos"
}

# Uptime Check para monitoramento de disponibilidade
resource "google_monitoring_uptime_check_config" "http_check" {
  display_name = "HTTP Uptime Check - ${var.uptime_check_host}"
  timeout      = "10s"
  period       = "60s"

  http_check {
    path         = var.uptime_check_path
    port         = var.uptime_check_port
    use_ssl      = var.uptime_check_use_ssl
    validate_ssl = var.uptime_check_validate_ssl
  }

  monitored_resource {
    type = "uptime_url"
    labels = {
      project_id = var.project_id
      host       = var.uptime_check_host
    }
  }

  content_matchers {
    content = var.uptime_check_expected_content
    matcher = "CONTAINS_STRING"
  }
}

