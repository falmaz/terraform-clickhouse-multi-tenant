output "database_name" {
  description = "Provisioned tenant database name."
  value       = module.tenant.database_name
}

output "role_name" {
  description = "Provisioned tenant role name."
  value       = module.tenant.role_name
}

output "username" {
  description = "Provisioned tenant username."
  value       = module.tenant.username
}

output "settings_profile_id" {
  description = "Provisioned tenant settings profile ID."
  value       = module.tenant.settings_profile_id
}

output "shared_grant_keys" {
  description = "Deterministic keys for cross-database read grants."
  value       = module.shared_reference_read.grant_keys
}
