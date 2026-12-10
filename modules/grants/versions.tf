terraform {
  required_version = ">= 1.5.0, < 2.0.0"

  required_providers {
    clickhousedbops = {
      source  = "ClickHouse/clickhousedbops"
      version = ">= 1.0.0, < 2.0.0"
    }
  }
}
