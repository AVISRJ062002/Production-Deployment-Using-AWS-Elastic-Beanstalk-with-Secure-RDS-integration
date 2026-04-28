output "endpoint" {
  description = "Database endpoint."
  value       = aws_db_instance.this.endpoint
}

output "address" {
  description = "Database hostname without the port."
  value       = aws_db_instance.this.address
}

output "port" {
  description = "Database port."
  value       = aws_db_instance.this.port
}

output "db_name" {
  description = "Database name."
  value       = aws_db_instance.this.db_name
}

output "master_user_secret_arn" {
  description = "Secrets Manager ARN containing the database credentials."
  value       = aws_db_instance.this.master_user_secret[0].secret_arn
}
