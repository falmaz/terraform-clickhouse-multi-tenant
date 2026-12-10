terraform {
  required_version = ">= 1.5.0, < 2.0.0"

  required_providers {
    clickhouse = {
      source  = "ClickHouse/clickhouse"
      version = ">= 3.44.0, < 4.0.0"
    }
  }
}
