output "bigquery_dataset_id" {
  description = "ID do dataset BigQuery criado para logs"
  value       = google_bigquery_dataset.logs_dataset.dataset_id
}

output "bigquery_dataset_location" {
  description = "Localização do dataset BigQuery"
  value       = google_bigquery_dataset.logs_dataset.location
}

output "log_sink_name" {
  description = "Nome do log sink criado"
  value       = google_logging_project_sink.bigquery_sink.name
}

output "notification_channel_id" {
  description = "ID do canal de notificação criado"
  value       = google_monitoring_notification_channel.email.id
  sensitive   = false
}

output "uptime_check_id" {
  description = "ID do uptime check configurado"
  value       = google_monitoring_uptime_check_config.http_check.uptime_check_id
}

output "alert_policy_ids" {
  description = "IDs das alert policies criadas"
  value = {
    high_latency      = google_monitoring_alert_policy.high_latency.id
    high_error_rate   = google_monitoring_alert_policy.high_error_rate.id
    uptime_check_fail = google_monitoring_alert_policy.uptime_check_failed.id
  }
}

output "slo_id" {
  description = "ID do SLO criado"
  value       = var.service_id != "" ? google_monitoring_slo.availability_slo[0].slo_id : null
}

