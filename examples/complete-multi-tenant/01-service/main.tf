terraform {
  required_version = ">= 1.5.0"

  required_providers {
    clickhouse = {
      source  = "ClickHouse/clickhouse"
      version = ">= 3.44.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = ">= 5.0.0"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "clickhouse" {
  organization_id = var.clickhouse_org_id
  token_key       = var.clickhouse_token_key
  token_secret    = var.clickhouse_token_secret
}

data "aws_nat_gateway" "this" {
  for_each = toset(var.nat_gateway_ids)
  id       = each.value
}

locals {
  nat_ip_access = [
    for nat_id in sort(var.nat_gateway_ids) : {
      source      = "${data.aws_nat_gateway.this[nat_id].public_ip}/32"
      description = "AWS NAT Gateway ${nat_id}"
    }
  ]
}

module "service" {
  source = "../../../modules/service"

  name                  = var.service_name
  cloud_provider        = "aws"
  region                = var.aws_region
  min_replica_memory_gb = 8
  max_replica_memory_gb = 24
  idle_scaling          = true
  idle_timeout_minutes  = 15
  deletion_protection   = true

  ip_access     = concat(var.office_ip_access, local.nat_ip_access)
  password_hash = base64sha256(var.clickhouse_admin_password)
}
