variable "project_name" {
  description = "Project identifier used in names."
  type        = string
}

variable "environment" {
  description = "Environment name used in names."
  type        = string
}

variable "app_name" {
  description = "Elastic Beanstalk application name."
  type        = string
}

variable "environment_name" {
  description = "Elastic Beanstalk environment name."
  type        = string
}

variable "platform_arn" {
  description = "Elastic Beanstalk platform ARN."
  type        = string
}

variable "region" {
  description = "AWS region exposed to the application at runtime."
  type        = string
}

variable "app_version_label" {
  description = "Version label for the application bundle."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for Elastic Beanstalk."
  type        = string
}

variable "app_subnet_ids" {
  description = "Private subnet IDs for Elastic Beanstalk instances."
  type        = list(string)
}

variable "lb_subnet_ids" {
  description = "Public subnet IDs for the load balancer."
  type        = list(string)
}

variable "app_sg_id" {
  description = "Application security group ID."
  type        = string
}

variable "lb_sg_id" {
  description = "Load balancer security group ID."
  type        = string
}

variable "instance_type" {
  description = "Elastic Beanstalk EC2 instance type."
  type        = string
}

variable "min_size" {
  description = "Minimum number of Elastic Beanstalk instances."
  type        = number
}

variable "max_size" {
  description = "Maximum number of Elastic Beanstalk instances."
  type        = number
}

variable "app_health_check_path" {
  description = "Health check path for the web application."
  type        = string
}

variable "db_secret_arn" {
  description = "Secrets Manager ARN containing the database credentials."
  type        = string
}

variable "db_name" {
  description = "Database name exposed to the application."
  type        = string
}

variable "db_host" {
  description = "Database hostname exposed to the application."
  type        = string
}

variable "db_port" {
  description = "Database port exposed to the application."
  type        = number
}

variable "db_engine" {
  description = "Database engine exposed to the application."
  type        = string
}

variable "s3_bucket" {
  description = "S3 bucket that stores the application bundle."
  type        = string
}

variable "s3_key" {
  description = "S3 key for the application bundle."
  type        = string
}
