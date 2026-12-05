locals {
  grants_map = {
    for g in var.grants :
    "${coalesce(g.database_name, "*")}/${coalesce(g.table_name, "*")}/${coalesce(g.column_name, "*")}/${g.privilege_name}" => g
  }
}

resource "clickhousedbops_database" "this" {
  for_each = toset(var.create_databases)

  name         = each.value
  cluster_name = var.cluster_name
}

resource "clickhousedbops_grant_privilege" "this" {
  for_each = local.grants_map

  privilege_name    = each.value.privilege_name
  database_name     = each.value.database_name
  table_name        = each.value.table_name
  column_name       = each.value.column_name
  grantee_role_name = var.grantee_role_name
  grantee_user_name = var.grantee_user_name
  grant_option      = each.value.grant_option
  cluster_name      = var.cluster_name

  depends_on = [clickhousedbops_database.this]

  lifecycle {
    precondition {
      condition     = (var.grantee_role_name != null) != (var.grantee_user_name != null)
      error_message = "Exactly one of grantee_role_name or grantee_user_name must be specified."
    }
  }
}
