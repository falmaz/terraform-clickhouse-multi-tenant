resource "clickhouse_service" "this" {
  name           = var.name
  cloud_provider = var.cloud_provider
  region         = var.region
  tier           = var.tier

  min_replica_memory_gb = var.min_replica_memory_gb
  max_replica_memory_gb = var.max_replica_memory_gb
  num_replicas          = var.num_replicas

  idle_scaling         = var.idle_scaling
  idle_timeout_minutes = var.idle_scaling ? var.idle_timeout_minutes : null

  deletion_protection = var.deletion_protection
  release_channel     = var.release_channel
  readonly            = var.warehouse_id != null ? var.readonly : (var.readonly ? true : null)
  warehouse_id        = var.warehouse_id

  password_hash = var.password_hash

  ip_access = var.ip_access

  tags = var.tags

  lifecycle {
    precondition {
      condition     = var.max_replica_memory_gb >= var.min_replica_memory_gb
      error_message = "max_replica_memory_gb must be greater than or equal to min_replica_memory_gb."
    }

    precondition {
      condition     = length(var.ip_access) > 0
      error_message = "At least one entry in ip_access must be provided."
    }

    precondition {
      condition = var.allow_public_access || !anytrue([
        for entry in var.ip_access : entry.source == "0.0.0.0/0"
      ])
      error_message = "0.0.0.0/0 in ip_access is blocked by default. Set allow_public_access = true to override explicitly."
    }

    precondition {
      condition     = !var.readonly ? true : (var.warehouse_id == null ? false : length(trimspace(var.warehouse_id)) > 0)
      error_message = "warehouse_id must be set when readonly = true."
    }
  }
}
