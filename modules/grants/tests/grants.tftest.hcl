mock_provider "clickhousedbops" {}

run "grants_table_and_column_scoped_privileges_to_role" {
  command = plan

  variables {
    grantee_role_name = "bi_readonly_role"
    create_databases  = ["shared_dim"]
    grants = [
      {
        privilege_name = "SELECT"
        database_name  = "shared_dim"
        table_name     = "stores"
      },
      {
        privilege_name = "SELECT"
        database_name  = "shared_dim"
        table_name     = "products"
        column_name    = "sku"
      }
    ]
  }

  assert {
    condition     = length(clickhousedbops_database.this) == 1
    error_message = "Expected shared_dim database to be planned."
  }

  assert {
    condition     = length(clickhousedbops_grant_privilege.this) == 2
    error_message = "Expected two privilege grant resources."
  }

  assert {
    condition     = contains(output.grant_keys, "shared_dim/stores/*/SELECT") && contains(output.grant_keys, "shared_dim/products/sku/SELECT")
    error_message = "Grant keys must be deterministic and independent of list order."
  }
}

run "rejects_both_user_and_role_grantees" {
  command = plan

  variables {
    grantee_role_name = "bi_readonly_role"
    grantee_user_name = "bi_user"
    grants = [
      {
        privilege_name = "SELECT"
        database_name  = "shared_dim"
      }
    ]
  }

  expect_failures = [
    clickhousedbops_grant_privilege.this,
  ]
}

run "rejects_missing_grantee" {
  command = plan

  variables {
    grants = [
      {
        privilege_name = "SELECT"
        database_name  = "shared_dim"
      }
    ]
  }

  expect_failures = [
    clickhousedbops_grant_privilege.this,
  ]
}
