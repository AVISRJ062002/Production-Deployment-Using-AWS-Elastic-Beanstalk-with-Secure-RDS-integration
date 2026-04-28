output "application_url" {
  description = "Public URL for the Elastic Beanstalk application."
  value       = "http://${module.beanstalk.environment_cname}"
}

output "health_url" {
  description = "Public health check URL for the Elastic Beanstalk application."
  value       = "http://${module.beanstalk.environment_cname}${var.app_health_check_path}"
}

output "beanstalk_application_name" {
  description = "Elastic Beanstalk application name."
  value       = module.beanstalk.application_name
}

output "beanstalk_environment_name" {
  description = "Elastic Beanstalk environment name."
  value       = module.beanstalk.environment_name
}

output "public_subnets" {
  description = "Public subnet IDs."
  value       = module.network.public_subnet_ids
}

output "private_subnets" {
  description = "Private subnet IDs."
  value       = module.network.private_subnet_ids
}

output "rds_endpoint" {
  description = "Database endpoint."
  value       = module.database.endpoint
}

output "rds_secret_arn" {
  description = "Secrets Manager ARN storing the database credentials."
  value       = module.database.master_user_secret_arn
  sensitive   = true
}

output "admin_instance_id" {
  description = "Admin EC2 instance ID."
  value       = module.admin.instance_id
}

output "admin_ssm_start_session_command" {
  description = "Command used to connect to the admin instance with Session Manager."
  value       = "aws ssm start-session --target ${module.admin.instance_id}"
}
