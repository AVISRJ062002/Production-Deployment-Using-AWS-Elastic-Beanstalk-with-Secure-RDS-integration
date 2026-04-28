variable "project_name" {
  description = "Project identifier used in names."
  type        = string
}

variable "environment" {
  description = "Environment name used in names."
  type        = string
}

variable "vpc_id" {
  description = "VPC ID for the security groups."
  type        = string
}

variable "vpc_cidr" {
  description = "VPC CIDR used for internal traffic rules."
  type        = string
}

variable "app_port" {
  description = "Application port served by Elastic Beanstalk instances."
  type        = number
}

variable "db_port" {
  description = "Database port."
  type        = number
}
