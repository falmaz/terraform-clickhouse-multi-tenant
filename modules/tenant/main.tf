locals {
  database_name         = coalesce(var.database_name, var.tenant_name)
  role_name             = coalesce(var.role_name, "${var.tenant_name}_role")
  username              = coalesce(var.username, "${var.tenant_name}_user")
  settings_profile_name = coalesce(var.settings_profile_name, "${var.tenant_name}_limits")

  generate_password    = var.password_sha256_hash == null
  password_sha256_hash = local.generate_password ? sha256(random_password.this[0].result) : var.password_sha256_hash

  is_const_guardrail = var.guardrail_writability == "CONST"

  default_guardrail_settings = {
    max_memory_usage = {
      value       = tostring(var.resource_guardrails.max_memory_usage_bytes)
      min         = null
      max         = local.is_const_guardrail ? null : tostring(var.resource_guardrails.max_memory_usage_bytes)
      writability = var.guardrail_writability
    }
    max_execution_time = {
      value       = tostring(var.resource_guardrails.max_execution_time_seconds)
      min         = null
      max         = local.is_const_guardrail ? null : tostring(var.resource_guardrails.max_execution_time_seconds)
      writability = var.guardrail_writability
    }
    max_threads = {
      value       = tostring(var.resource_guardrails.max_threads)
      min         = null
      max         = local.is_const_guardrail ? null : tostring(var.resource_guardrails.max_threads)
      writability = var.guardrail_writability
    }
    max_result_rows = {
      value       = tostring(var.resource_guardrails.max_result_rows)
      min         = null
      max         = local.is_const_guardrail ? null : tostring(var.resource_guardrails.max_result_rows)
      writability = var.guardrail_writability
    }
  }

  effective_settings = var.enable_resource_guardrails ? merge(local.default_guardrail_settings, var.extra_settings) : var.extra_settings

  extra_grants_map = {
    for g in var.extra_grants :
    "${g.database_name}/${coalesce(g.table_name, "*")}/${coalesce(g.column_name, "*")}/${g.privilege_name}" => g
  }
}

resource "clickhousedbops_database" "this" {
  name         = local.database_name
  cluster_name = var.cluster_name
  comment      = var.database_comment
}

resource "clickhousedbops_role" "this" {
  name         = local.role_name
  cluster_name = var.cluster_name
}

resource "clickhousedbops_settings_profile" "this" {
  count = length(local.effective_settings) > 0 ? 1 : 0

  name         = local.settings_profile_name
  cluster_name = var.cluster_name
}

resource "clickhousedbops_setting" "this" {
  for_each = local.effective_settings

  settings_profile_id = clickhousedbops_settings_profile.this[0].id
  cluster_name        = var.cluster_name
  name                = each.key
  value               = each.value.value
  min                 = each.value.min
  max                 = each.value.max
  writability         = each.value.writability
}

resource "clickhousedbops_settings_profile_association" "role" {
  count = length(local.effective_settings) > 0 ? 1 : 0

  settings_profile_id = clickhousedbops_settings_profile.this[0].id
  role_id             = clickhousedbops_role.this.id
  cluster_name        = var.cluster_name
}

resource "clickhousedbops_grant_privilege" "tenant_db" {
  for_each = toset(var.database_privileges)

  privilege_name    = each.value
  database_name     = clickhousedbops_database.this.name
  grantee_role_name = clickhousedbops_role.this.name
  grant_option      = false
  cluster_name      = var.cluster_name
}

resource "clickhousedbops_grant_privilege" "tenant_global" {
  for_each = toset(var.global_privileges)

  privilege_name    = each.value
  database_name     = null
  table_name        = null
  grantee_role_name = clickhousedbops_role.this.name
  grant_option      = false
  cluster_name      = var.cluster_name
}

resource "clickhousedbops_grant_privilege" "extra" {
  for_each = local.extra_grants_map

  privilege_name    = each.value.privilege_name
  database_name     = each.value.database_name
  table_name        = each.value.table_name
  column_name       = each.value.column_name
  grantee_role_name = clickhousedbops_role.this.name
  grant_option      = each.value.grant_option
  cluster_name      = var.cluster_name
}

resource "random_password" "this" {
  count = local.generate_password ? 1 : 0

  length           = var.password_length
  special          = true
  override_special = "!#$%&*()-_=+[]{}<>:?"
}

resource "clickhousedbops_user" "this" {
  name                 = local.username
  cluster_name         = var.cluster_name
  password_sha256_hash = local.password_sha256_hash
  host_ips             = var.allowed_host_ips
}

resource "clickhousedbops_grant_role" "this" {
  role_name         = clickhousedbops_role.this.name
  grantee_user_name = clickhousedbops_user.this.name
  admin_option      = false
  cluster_name      = var.cluster_name
}
