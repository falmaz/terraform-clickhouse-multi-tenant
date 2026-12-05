variable "name" {
  description = "Display name of the ClickHouse Cloud service."
  type        = string

  validation {
    condition     = length(trimspace(var.name)) > 0
    error_message = "name must be a non-empty string."
  }
}

variable "cloud_provider" {
  description = "Cloud provider hosting the ClickHouse Cloud service (aws, gcp, or azure)."
  type        = string
  default     = "aws"

  validation {
    condition     = contains(["aws", "gcp", "azure"], var.cloud_provider)
    error_message = "cloud_provider must be one of: aws, gcp, azure."
  }
}

variable "region" {
  description = "Cloud region where the ClickHouse Cloud service is deployed (e.g. us-east-1, eu-central-1)."
  type        = string

  validation {
    condition     = length(trimspace(var.region)) > 0
    error_message = "region must be a non-empty string."
  }
}

variable "tier" {
  description = "Legacy ClickHouse Cloud service tier (development or production). Leave null for modern ClickHouse Cloud organizations."
  type        = string
  default     = null

  validation {
    condition     = var.tier == null ? true : contains(["development", "production"], var.tier)
    error_message = "tier must be null, development, or production."
  }
}

variable "min_replica_memory_gb" {
  description = "Minimum memory in GiB per replica."
  type        = number
  default     = 8

  validation {
    condition     = var.min_replica_memory_gb >= 8 && var.min_replica_memory_gb % 4 == 0
    error_message = "min_replica_memory_gb must be >= 8 and a multiple of 4."
  }
}

variable "max_replica_memory_gb" {
  description = "Maximum memory in GiB per replica."
  type        = number
  default     = 16

  validation {
    condition     = var.max_replica_memory_gb >= 8 && var.max_replica_memory_gb % 4 == 0
    error_message = "max_replica_memory_gb must be >= 8 and a multiple of 4."
  }
}

variable "num_replicas" {
  description = "Number of replicas for the service. Leave null to use the organization default."
  type        = number
  default     = null

  validation {
    condition     = var.num_replicas == null ? true : var.num_replicas >= 1
    error_message = "num_replicas must be >= 1 when specified."
  }
}

variable "idle_scaling" {
  description = "Enable automatic suspension when the service is idle."
  type        = bool
  default     = true
}

variable "idle_timeout_minutes" {
  description = "Inactivity duration in minutes before idle scaling suspends the service."
  type        = number
  default     = 15

  validation {
    condition     = var.idle_timeout_minutes >= 5
    error_message = "idle_timeout_minutes must be at least 5 minutes."
  }
}

variable "deletion_protection" {
  description = "Prevent accidental destruction of the ClickHouse Cloud service."
  type        = bool
  default     = true
}

variable "release_channel" {
  description = "ClickHouse release channel (default, fast, or slow)."
  type        = string
  default     = "default"

  validation {
    condition     = contains(["default", "fast", "slow"], var.release_channel)
    error_message = "release_channel must be one of: default, fast, slow."
  }
}

variable "readonly" {
  description = "Deploy as a read-only secondary service (requires warehouse_id)."
  type        = bool
  default     = false
}

variable "warehouse_id" {
  description = "Optional warehouse ID to share storage with an existing primary service."
  type        = string
  default     = null
}

variable "password_hash" {
  description = "Optional base64-encoded SHA-256 hash (e.g. base64sha256(password)) for the default admin user."
  type        = string
  default     = null
  sensitive   = true

  validation {
    condition     = var.password_hash == null ? true : length(var.password_hash) == 44 && can(base64decode(var.password_hash))
    error_message = "password_hash must be a 44-character base64-encoded SHA-256 digest (use base64sha256(), not hex sha256())."
  }
}

variable "ip_access" {
  description = "List of CIDR blocks or IP addresses allowed to connect to the service."
  type = list(object({
    source      = string
    description = string
  }))
  default = []
}

variable "allow_public_access" {
  description = "Explicit safety latch required to permit 0.0.0.0/0 in ip_access."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Map of key-value tags applied to the ClickHouse Cloud service."
  type        = map(string)
  default     = {}
}
