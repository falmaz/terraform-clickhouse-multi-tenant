output "created_databases" {
  description = "List of databases created by this module."
  value       = sort(keys(clickhousedbops_database.this))
}

output "grant_keys" {
  description = "Deterministic keys of all applied privilege grants."
  value       = sort(keys(clickhousedbops_grant_privilege.this))
}
