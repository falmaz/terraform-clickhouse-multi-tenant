terraform {
  required_version = "= 1.11.4"

  required_providers {
    clickhousedbops = {
      source  = "ClickHouse/clickhousedbops"
      version = "~> 1.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "= 3.6.3"
    }
  }
}

provider "clickhousedbops" {
  host     = var.clickhouse_host
  port     = var.clickhouse_native_port
  protocol = "native"
  auth_config = {
    strategy = "password"
    username = var.clickhouse_admin_user
    password = var.clickhouse_admin_password
  }
}

module "tenant" {
  source = "../../modules/tenant"

  tenant_name          = var.tenant_name
  cluster_name         = var.cluster_name
  password_sha256_hash = var.tenant_password_sha256_hash
}

module "shared_reference_read" {
  source = "../../modules/grants"

  grantee_role_name = module.tenant.role_name
  cluster_name      = var.cluster_name
  create_databases  = ["shared_reference"]
  grants = [
    {
      privilege_name = "SELECT"
      database_name  = "shared_reference"
    }
  ]
}
