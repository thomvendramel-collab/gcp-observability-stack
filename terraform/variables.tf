variable "project_id" {
  description = "GCP Project ID onde os recursos serão criados"
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{4,28}[a-z0-9]$", var.project_id))
    error_message = "Project ID deve seguir o padrão GCP (min 6, max 30 caracteres, apenas letras minúsculas, números e hífens)."
  }
}

variable "region" {
  description = "GCP Region para recursos regionais"
  type        = string
  default     = "us-central1"
}

variable "environment" {
  description = "Ambiente de deploy (development, staging, production)"
  type        = string
  default     = "production"
  
  validation {
    condition     = contains(["development", "staging", "production"], var.environment)
    error_message = "Environment deve ser: development, staging ou production."
  }
}

variable "alert_email" {
  description = "Email para receber notificações de alertas"
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}$", var.alert_email))
    error_message = "Email deve ter um formato válido."
  }
}

variable "log_filter" {
  description = "Filtro para logs a serem exportados para BigQuery (sintaxe do Cloud Logging)"
  type        = string
  default     = "severity>=ERROR"
}

variable "uptime_check_host" {
  description = "Hostname ou IP para o uptime check"
  type        = string
  default     = "example.com"
}

variable "uptime_check_path" {
  description = "Caminho para o endpoint do uptime check"
  type        = string
  default     = "/health"
}

variable "uptime_check_port" {
  description = "Porta para o uptime check"
  type        = number
  default     = 80
}

variable "uptime_check_use_ssl" {
  description = "Usar SSL para o uptime check"
  type        = bool
  default     = true
}

variable "uptime_check_validate_ssl" {
  description = "Validar certificado SSL no uptime check"
  type        = bool
  default     = true
}

variable "uptime_check_expected_content" {
  description = "Conteúdo esperado na resposta do uptime check"
  type        = string
  default     = "ok"
}

variable "latency_threshold_ms" {
  description = "Threshold de latência em milissegundos para alertas"
  type        = number
  default     = 1000
}

variable "error_rate_threshold" {
  description = "Threshold de taxa de erro (requisições por segundo) para alertas"
  type        = number
  default     = 10
}

variable "service_id" {
  description = "ID do serviço para SLO (formato: projects/PROJECT_ID/services/SERVICE_ID)"
  type        = string
  default     = ""
}

