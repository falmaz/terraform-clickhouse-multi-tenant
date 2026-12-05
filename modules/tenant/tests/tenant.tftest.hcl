mock_provider "clickhousedbops" {}
mock_provider "random" {}

run "provisions_isolated_tenant_with_writable_ceilings" {
  command = plan

  variables {
    tenant_name          = "acme_analytics"
    password_sha256_hash = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
  }

  assert {
    condition     = clickhousedbops_database.this.name == "acme_analytics"
    error_message = "Database name should default to tenant_name."
  }

  assert {
    condition     = clickhousedbops_role.this.name == "acme_analytics_role"
    error_message = "Role name should default to <tenant_name>_role."
  }

  assert {
    condition     = clickhousedbops_user.this.name == "acme_analytics_user"
    error_message = "Username should default to <tenant_name>_user."
  }

  assert {
    condition     = length(random_password.this) == 0
    error_message = "random_password must not be created when password_sha256_hash is supplied."
  }

  assert {
    condition     = length(clickhousedbops_settings_profile.this) == 1
    error_message = "Resource guardrail settings profile should be enabled by default."
  }

  assert {
    condition     = clickhousedbops_setting.this["max_memory_usage"].writability == "WRITABLE" && clickhousedbops_setting.this["max_memory_usage"].max == "4294967296"
    error_message = "Default guardrails should set WRITABLE with a max ceiling."
  }

  assert {
    condition     = clickhousedbops_grant_privilege.tenant_global["CREATE TEMPORARY TABLE"].database_name == null
    error_message = "CREATE TEMPORARY TABLE must be granted at global scope (database_name = null)."
  }

  assert {
    condition     = !contains(keys(clickhousedbops_grant_privilege.tenant_db), "CREATE TEMPORARY TABLE") && !contains(keys(clickhousedbops_grant_privilege.tenant_db), "ALTER")
    error_message = "database_privileges must not include global-only or group privileges."
  }
}

run "enforces_const_guardrails_without_max" {
  command = plan

  variables {
    tenant_name           = "strict_tenant"
    password_sha256_hash  = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"
    guardrail_writability = "CONST"
  }

  assert {
    condition     = clickhousedbops_setting.this["max_memory_usage"].writability == "CONST" && clickhousedbops_setting.this["max_memory_usage"].max == null
    error_message = "CONST guardrails must omit max to avoid conflicting ClickHouse setting constraints."
  }
}

run "generates_password_when_hash_omitted" {
  command = plan

  variables {
    tenant_name = "beta_corp"
  }

  assert {
    condition     = length(random_password.this) == 1
    error_message = "random_password must be created when password_sha256_hash is null."
  }
}

run "rejects_invalid_password_hash" {
  command = plan

  variables {
    tenant_name          = "bad_hash"
    password_sha256_hash = "not-a-sha256-hex-digest"
  }

  expect_failures = [
    var.password_sha256_hash,
  ]
}
