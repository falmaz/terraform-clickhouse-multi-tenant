output "service_id" {
  description = "ClickHouse Cloud service ID."
  value       = module.service.service_id
}

output "service_https_host" {
  description = "ClickHouse Cloud HTTPS host."
  value       = module.service.https_host
}

output "service_native_host" {
  description = "ClickHouse Cloud native TLS host (feed into 02-tenants)."
  value       = module.service.native_host
}

output "service_native_port" {
  description = "ClickHouse Cloud native TLS port (feed into 02-tenants)."
  value       = module.service.native_port
}
