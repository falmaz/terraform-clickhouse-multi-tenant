variable "tenant_name" {
  description = "Short, identifier-safe tenant slug (lowercase alphanumeric and underscores, e.g. acme_analytics)."
  type        = string

  validation {
    condition     = can(regex("^[a-z][a-z0-9_]{1,47}$", var.tenant_name))
    error_message = "tenant_name must start with a lowercase letter and contain 2-48 lowercase letters, digits, or underscores."
  }
}

variable "database_name" {
  description = "Override database name. Defaults to var.tenant_name."
  type        = string
  default     = null
}

variable "database_comment" {
  description = "Optional comment attached to the ClickHouse database."
  type        = string
  default     = "Managed by Terraform (terraform-clickhouse-multi-tenant)"
}

variable "role_name" {
  description = "Override ClickHouse role name. Defaults to <tenant_name>_role."
  type        = string
  default     = null
}

variable "username" {
  description = "Override ClickHouse username. Defaults to <tenant_name>_user."
  type        = string
  default     = null
}

variable "settings_profile_name" {
  description = "Override ClickHouse settings profile name. Defaults to <tenant_name>_limits."
  type        = string
  default     = null
}

variable "cluster_name" {
  description = "Optional ClickHouse cluster name (ON CLUSTER). Leave null for ClickHouse Cloud."
  type        = string
  default     = null
}

variable "database_privileges" {
  description = "Canonical leaf ClickHouse privileges granted to the tenant role on its dedicated database. Avoid privilege groups (e.g. ALTER, ALL) and global-only privileges (e.g. CREATE TEMPORARY TABLE)."
  type        = list(string)
  default = [
    "SELECT",
    "INSERT",
    "CREATE TABLE",
    "CREATE VIEW",
    "DROP TABLE",
    "DROP VIEW",
    "TRUNCATE",
    "ALTER ADD COLUMN",
    "ALTER MODIFY COLUMN",
    "ALTER DROP COLUMN",
    "ALTER UPDATE",
    "ALTER DELETE",
    "SHOW TABLES",
    "SHOW DICTIONARIES",
  ]
}

variable "global_privileges" {
  description = "Global-scope (*.*) privileges granted to the tenant role (e.g. CREATE TEMPORARY TABLE, which ClickHouse does not allow at database scope)."
  type        = list(string)
  default     = ["CREATE TEMPORARY TABLE"]
}

variable "extra_grants" {
  description = "Additional cross-database or table/column-scoped privileges granted to the tenant role (e.g. read-only access to a shared reference DB)."
  type = list(object({
    privilege_name = string
    database_name  = string
    table_name     = optional(string, null)
    column_name    = optional(string, null)
    grant_option   = optional(bool, false)
  }))
  default = []
}

variable "enable_resource_guardrails" {
  description = "Attach a ClickHouse settings profile with memory, execution time, thread, and result-row caps to prevent noisy-neighbor impact."
  type        = bool
  default     = true
}

variable "guardrail_writability" {
  description = "Enforcement mode for resource guardrails: WRITABLE (sets value and max ceiling so tenants can lower limits per query but never exceed them) or CONST (locks value strictly with no min/max)."
  type        = string
  default     = "WRITABLE"

  validation {
    condition     = contains(["WRITABLE", "CONST"], var.guardrail_writability)
    error_message = "guardrail_writability must be either WRITABLE or CONST."
  }
}

variable "resource_guardrails" {
  description = "Resource limits applied via the tenant ClickHouse settings profile."
  type = object({
    max_memory_usage_bytes     = optional(number, 4294967296) # 4 GiB
    max_execution_time_seconds = optional(number, 120)
    max_threads                = optional(number, 8)
    max_result_rows            = optional(number, 1000000)
  })
  default = {}
}

variable "extra_settings" {
  description = "Additional ClickHouse settings added to the tenant settings profile."
  type = map(object({
    value       = optional(string, null)
    min         = optional(string, null)
    max         = optional(string, null)
    writability = optional(string, null)
  }))
  default = {}
}

variable "password_sha256_hash" {
  description = "Optional pre-hashed SHA-256 hex password for the tenant user. When set, no random password is generated or stored in state."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.password_sha256_hash == null ? true : can(regex("^[a-fA-F0-9]{64}$", var.password_sha256_hash))
    error_message = "password_sha256_hash must be a 64-character hex SHA-256 digest."
  }
}

variable "password_length" {
  description = "Length of the generated password when password_sha256_hash is not provided."
  type        = number
  default     = 32

  validation {
    condition     = var.password_length >= 20
    error_message = "password_length must be at least 20 characters."
  }
}

variable "allowed_host_ips" {
  description = "Optional set of client IP addresses or CIDRs permitted to authenticate as this tenant user."
  type        = set(string)
  default     = null
}
