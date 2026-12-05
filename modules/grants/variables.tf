variable "grantee_role_name" {
  description = "Existing ClickHouse role receiving the privileges. Mutually exclusive with grantee_user_name."
  type        = string
  default     = null
}

variable "grantee_user_name" {
  description = "Existing ClickHouse user receiving the privileges. Mutually exclusive with grantee_role_name."
  type        = string
  default     = null
}

variable "create_databases" {
  description = "Optional list of ClickHouse databases to ensure exist before applying grants."
  type        = list(string)
  default     = []
}

variable "grants" {
  description = "List of database, table, or column-scoped privileges to grant. Leave database_name/table_name null for wider scope."
  type = list(object({
    privilege_name = string
    database_name  = optional(string, null)
    table_name     = optional(string, null)
    column_name    = optional(string, null)
    grant_option   = optional(bool, false)
  }))

  validation {
    condition     = length(var.grants) > 0
    error_message = "At least one grant entry must be provided."
  }
}

variable "cluster_name" {
  description = "Optional ClickHouse cluster name (ON CLUSTER). Leave null for ClickHouse Cloud."
  type        = string
  default     = null
}
