variable "clickhouse_host" {
  description = "Self-hosted ClickHouse hostname."
  type        = string
  default     = "127.0.0.1"
}

variable "clickhouse_native_port" {
  description = "Self-hosted ClickHouse native TCP port."
  type        = number
  default     = 9000
}

variable "clickhouse_admin_user" {
  description = "Admin username."
  type        = string
  default     = "default"
}

variable "clickhouse_admin_password" {
  description = "Admin password."
  type        = string
  sensitive   = true
}

variable "cluster_name" {
  description = "ClickHouse ON CLUSTER name (e.g. default for replicated Altinity operator clusters)."
  type        = string
  default     = null
}

variable "tenant_name" {
  description = "Tenant slug."
  type        = string
  default     = "demo_tenant"
}

variable "tenant_password_sha256_hash" {
  description = "Pre-hashed SHA-256 hex digest for the tenant user (keeps plaintext password out of Terraform state)."
  type        = string
  sensitive   = true
}
