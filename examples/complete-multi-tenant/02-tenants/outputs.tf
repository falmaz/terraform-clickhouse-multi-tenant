output "retail_secret_arn" {
  description = "AWS Secrets Manager ARN for retail_analytics credentials."
  value       = aws_secretsmanager_secret.tenant["retail_analytics"].arn
}

output "finance_secret_arn" {
  description = "AWS Secrets Manager ARN for finance_reporting credentials."
  value       = aws_secretsmanager_secret.tenant["finance_reporting"].arn
}
