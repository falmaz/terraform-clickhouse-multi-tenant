mock_provider "clickhouse" {}

run "provisions_service_with_safe_defaults" {
  command = plan

  variables {
    name                  = "analytics-prod"
    cloud_provider        = "aws"
    region                = "us-east-1"
    min_replica_memory_gb = 8
    max_replica_memory_gb = 16
    password_hash         = "n4bQgYhMfWWaL+qgxVrQFaO/TxsrC4Is0V1sFbDwCgg="
    ip_access = [
      {
        source      = "198.51.100.10/32"
        description = "Office VPN"
      }
    ]
  }

  assert {
    condition     = clickhouse_service.this.deletion_protection == true
    error_message = "deletion_protection must default to true."
  }

  assert {
    condition     = var.tier == null
    error_message = "tier must default to null for modern ClickHouse Cloud orgs."
  }

  assert {
    condition     = clickhouse_service.this.idle_scaling == true
    error_message = "idle_scaling must default to true."
  }

  assert {
    condition     = length(output.ip_access) == 1
    error_message = "Expected one IP allowlist rule."
  }
}

run "blocks_public_cidr_by_default" {
  command = plan

  variables {
    name           = "unsafe-public"
    cloud_provider = "aws"
    region         = "us-east-1"
    ip_access = [
      {
        source      = "0.0.0.0/0"
        description = "World"
      }
    ]
  }

  expect_failures = [
    clickhouse_service.this,
  ]
}

run "rejects_hex_sha256_password_hash" {
  command = plan

  variables {
    name           = "hex-hash"
    cloud_provider = "aws"
    region         = "us-east-1"
    password_hash  = "9f86d081884c7d659a2feaa0c55ad015a3bf4f1b2b0b822cd15d6c15b0f00a08"
    ip_access = [
      {
        source      = "198.51.100.10/32"
        description = "Office VPN"
      }
    ]
  }

  expect_failures = [
    var.password_hash,
  ]
}

run "rejects_max_memory_below_min_memory" {
  command = plan

  variables {
    name                  = "bad-sizing"
    cloud_provider        = "aws"
    region                = "us-east-1"
    min_replica_memory_gb = 16
    max_replica_memory_gb = 8
    ip_access = [
      {
        source      = "198.51.100.10/32"
        description = "Office VPN"
      }
    ]
  }

  expect_failures = [
    clickhouse_service.this,
  ]
}

run "rejects_readonly_without_warehouse_id" {
  command = plan

  variables {
    name           = "orphan-readonly"
    cloud_provider = "aws"
    region         = "us-east-1"
    readonly       = true
    ip_access = [
      {
        source      = "198.51.100.10/32"
        description = "Office VPN"
      }
    ]
  }

  expect_failures = [
    clickhouse_service.this,
  ]
}
