variable "aws_region" {
  description = "AWS region for Secrets Manager."
  type        = string
  default     = "us-east-1"
}

variable "clickhouse_native_host" {
  description = "ClickHouse Cloud native TLS host (from 01-service output)."
  type        = string
}

variable "clickhouse_native_port" {
  description = "ClickHouse Cloud native TLS port (from 01-service output)."
  type        = number
  default     = 9440
}

variable "clickhouse_https_host" {
  description = "ClickHouse Cloud HTTPS host written into tenant connection secrets."
  type        = string
}

variable "clickhouse_admin_password" {
  description = "Admin password for the ClickHouse Cloud service."
  type        = string
  sensitive   = true
}

variable "aws_secret_kms_key_id" {
  description = "Optional KMS key ARN/alias for encrypting Secrets Manager secrets."
  type        = string
  default     = null
}
