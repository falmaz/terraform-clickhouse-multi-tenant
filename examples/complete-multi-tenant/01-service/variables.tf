variable "aws_region" {
  description = "AWS region for ClickHouse Cloud and NAT Gateway lookups."
  type        = string
  default     = "us-east-1"
}

variable "service_name" {
  description = "Name of the ClickHouse Cloud service."
  type        = string
  default     = "platform-analytics-prod"
}

variable "clickhouse_org_id" {
  description = "ClickHouse Cloud organization ID."
  type        = string
}

variable "clickhouse_token_key" {
  description = "ClickHouse Cloud API token key."
  type        = string
  sensitive   = true
}

variable "clickhouse_token_secret" {
  description = "ClickHouse Cloud API token secret."
  type        = string
  sensitive   = true
}

variable "clickhouse_admin_password" {
  description = "Admin password for bootstrapping the ClickHouse Cloud service."
  type        = string
  sensitive   = true
}

variable "nat_gateway_ids" {
  description = "AWS NAT Gateway IDs whose EIPs will be allowlisted automatically."
  type        = list(string)
  default     = []
}

variable "office_ip_access" {
  description = "Static CIDRs allowed to reach the ClickHouse Cloud service."
  type = list(object({
    source      = string
    description = string
  }))
}
