variable "region" {
  description = "AWS region for all resources."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Project identifier used in names and tags."
  type        = string
  default     = "flask-beanstalk"
}

variable "environment" {
  description = "Environment name such as dev, staging, or prod."
  type        = string
  default     = "dev"
}

variable "beanstalk_app_name" {
  description = "Elastic Beanstalk application name."
  type        = string
  default     = "flask-beanstalk-app"
}

variable "beanstalk_env_name" {
  description = "Elastic Beanstalk environment name."
  type        = string
  default     = "flask-beanstalk-env"
}

variable "beanstalk_platform_arn" {
  description = "Elastic Beanstalk platform ARN verified in us-east-1 on 2026-04-27."
  type        = string
  default     = "arn:aws:elasticbeanstalk:us-east-1::platform/Python 3.12 running on 64bit Amazon Linux 2023/4.12.1"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC."
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDR blocks."
  type        = list(string)
  default     = ["10.0.0.0/24", "10.0.1.0/24"]
}

variable "private_subnet_cidrs" {
  description = "Private subnet CIDR blocks."
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.11.0/24"]
}

variable "availability_zones" {
  description = "Availability zones used for the VPC."
  type        = list(string)
  default     = ["us-east-1a", "us-east-1b"]
}

variable "app_instance_type" {
  description = "Elastic Beanstalk EC2 instance type."
  type        = string
  default     = "t3.small"
}

variable "app_min_size" {
  description = "Minimum number of Elastic Beanstalk instances."
  type        = number
  default     = 2
}

variable "app_max_size" {
  description = "Maximum number of Elastic Beanstalk instances."
  type        = number
  default     = 4
}

variable "app_health_check_path" {
  description = "Health check path used by Elastic Beanstalk and the ALB."
  type        = string
  default     = "/health"
}

variable "admin_instance_type" {
  description = "Admin EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "db_engine" {
  description = "RDS engine. Supported values in this project are mysql and postgres."
  type        = string
  default     = "mysql"

  validation {
    condition     = contains(["mysql", "postgres"], var.db_engine)
    error_message = "db_engine must be either mysql or postgres."
  }
}

variable "db_name" {
  description = "Initial database name."
  type        = string
  default     = "appdb"
}

variable "db_username" {
  description = "RDS master username. The password is managed by RDS in Secrets Manager."
  type        = string
  default     = "appadmin"
}

variable "db_port" {
  description = "Optional override for the database port."
  type        = number
  default     = null
  nullable    = true
}

variable "db_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "Initial RDS storage size in GiB."
  type        = number
  default     = 20
}

variable "db_max_allocated_storage" {
  description = "Maximum autoscaled RDS storage in GiB."
  type        = number
  default     = 100
}

variable "db_backup_retention_period" {
  description = "Number of days to keep automated RDS backups."
  type        = number
  default     = 7
}

variable "db_multi_az" {
  description = "Whether to enable Multi-AZ for the RDS instance."
  type        = bool
  default     = false
}

variable "db_deletion_protection" {
  description = "Whether to protect the database from accidental deletion."
  type        = bool
  default     = true
}
