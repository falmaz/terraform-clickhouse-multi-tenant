output "service_id" {
  description = "Unique ClickHouse Cloud service ID."
  value       = clickhouse_service.this.id
}

output "service_name" {
  description = "Display name of the ClickHouse Cloud service."
  value       = clickhouse_service.this.name
}

output "https_host" {
  description = "HTTPS endpoint hostname for the ClickHouse Cloud service."
  value       = try(clickhouse_service.this.endpoints.https.host, null)
}

output "https_port" {
  description = "HTTPS endpoint port for the ClickHouse Cloud service."
  value       = try(clickhouse_service.this.endpoints.https.port, null)
}

output "native_host" {
  description = "Native TLS endpoint hostname for the ClickHouse Cloud service."
  value       = try(clickhouse_service.this.endpoints.nativesecure.host, null)
}

output "native_port" {
  description = "Native TLS endpoint port for the ClickHouse Cloud service."
  value       = try(clickhouse_service.this.endpoints.nativesecure.port, null)
}

output "iam_role" {
  description = "IAM role ARN provisioned by ClickHouse Cloud for S3/cloud integrations."
  value       = clickhouse_service.this.iam_role
}

output "private_endpoint_service_id" {
  description = "PrivateLink / Private Service Connect endpoint service ID."
  value       = try(clickhouse_service.this.private_endpoint_config.endpoint_service_id, null)
}

output "private_dns_hostname" {
  description = "Private DNS hostname when accessed over a private endpoint."
  value       = try(clickhouse_service.this.private_endpoint_config.private_dns_hostname, null)
}

output "ip_access" {
  description = "IP allowlist applied to the service."
  value       = var.ip_access
}
