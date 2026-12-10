terraform {
  required_version = "= 1.11.4"

  required_providers {
    clickhousedbops = {
      source  = "ClickHouse/clickhousedbops"
      version = "~> 1.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "= 5.80.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "= 3.6.3"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "clickhousedbops" {
  host     = var.clickhouse_native_host
  port     = var.clickhouse_native_port
  protocol = "nativesecure"
  auth_config = {
    strategy = "password"
    username = "default"
    password = var.clickhouse_admin_password
  }
}

module "tenant_retail" {
  source = "../../../modules/tenant"

  tenant_name = "retail_analytics"
  resource_guardrails = {
    max_memory_usage_bytes     = 8589934592 # 8 GiB
    max_execution_time_seconds = 180
    max_threads                = 8
    max_result_rows            = 5000000
  }
}

module "tenant_finance" {
  source = "../../../modules/tenant"

  tenant_name = "finance_reporting"
  resource_guardrails = {
    max_memory_usage_bytes     = 2147483648 # 2 GiB
    max_execution_time_seconds = 60
    max_threads                = 4
    max_result_rows            = 500000
  }
}

# Publish tenant connection bundles to AWS Secrets Manager in the AWS root stack
# (keeps modules/tenant 100% cloud-agnostic).
locals {
  tenant_metadata = {
    retail_analytics = {
      database = module.tenant_retail.database_name
      username = module.tenant_retail.username
    }
    finance_reporting = {
      database = module.tenant_finance.database_name
      username = module.tenant_finance.username
    }
  }

  tenant_passwords = {
    retail_analytics  = module.tenant_retail.generated_password
    finance_reporting = module.tenant_finance.generated_password
  }
}

resource "aws_secretsmanager_secret" "tenant" {
  for_each = local.tenant_metadata

  name                    = "clickhouse/tenants/${each.key}"
  description             = "ClickHouse connection credentials for tenant ${each.key}"
  kms_key_id              = var.aws_secret_kms_key_id
  recovery_window_in_days = 30
  tags                    = { Tenant = each.key }
}

resource "aws_secretsmanager_secret_version" "tenant" {
  for_each = local.tenant_metadata

  secret_id = aws_secretsmanager_secret.tenant[each.key].id
  secret_string = jsonencode({
    host        = var.clickhouse_https_host
    https_port  = 8443
    native_port = var.clickhouse_native_port
    database    = each.value.database
    username    = each.value.username
    password    = local.tenant_passwords[each.key]
    tls         = true
  })
}

# Allow finance_reporting read-only access to one curated table in retail_analytics
module "cross_tenant_finance_read" {
  source = "../../../modules/grants"

  grantee_role_name = module.tenant_finance.role_name
  grants = [
    {
      privilege_name = "SELECT"
      database_name  = module.tenant_retail.database_name
      table_name     = "gold_daily_revenue"
    }
  ]
}
