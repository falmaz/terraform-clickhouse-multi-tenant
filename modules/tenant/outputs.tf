output "database_name" {
  description = "Provisioned ClickHouse database name."
  value       = clickhousedbops_database.this.name
}

output "role_id" {
  description = "ClickHouse role ID."
  value       = clickhousedbops_role.this.id
}

output "role_name" {
  description = "ClickHouse role name."
  value       = clickhousedbops_role.this.name
}

output "user_id" {
  description = "ClickHouse user ID."
  value       = clickhousedbops_user.this.id
}

output "username" {
  description = "ClickHouse username."
  value       = clickhousedbops_user.this.name
}

output "settings_profile_id" {
  description = "ClickHouse settings profile ID enforcing tenant resource guardrails, or null if disabled."
  value       = try(clickhousedbops_settings_profile.this[0].id, null)
}

output "generated_password" {
  description = "Module-generated plaintext password when password_sha256_hash is not provided (null otherwise). Stored in Terraform state when generated; prefer passing password_sha256_hash in high-security environments."
  value       = try(random_password.this[0].result, null)
  sensitive   = true
}
