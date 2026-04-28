output "alb_sg_id" {
  description = "ALB security group ID."
  value       = aws_security_group.alb.id
}

output "app_sg_id" {
  description = "Application security group ID."
  value       = aws_security_group.app.id
}

output "admin_sg_id" {
  description = "Admin EC2 security group ID."
  value       = aws_security_group.admin.id
}

output "rds_sg_id" {
  description = "RDS security group ID."
  value       = aws_security_group.rds.id
}
