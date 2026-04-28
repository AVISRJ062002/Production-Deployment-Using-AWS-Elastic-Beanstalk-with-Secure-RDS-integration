variable "project_name" {
  description = "Project identifier used in names."
  type        = string
}

variable "environment" {
  description = "Environment name used in names."
  type        = string
}

variable "engine" {
  description = "RDS engine name."
  type        = string
}

variable "db_name" {
  description = "Initial database name."
  type        = string
}

variable "db_username" {
  description = "Master username for the database."
  type        = string
}

variable "port" {
  description = "Database port."
  type        = number
}

variable "instance_class" {
  description = "RDS instance class."
  type        = string
}

variable "allocated_storage" {
  description = "Initial allocated database storage in GiB."
  type        = number
}

variable "max_allocated_storage" {
  description = "Maximum autoscaled storage in GiB."
  type        = number
}

variable "backup_retention_period" {
  description = "Automated backup retention period in days."
  type        = number
}

variable "multi_az" {
  description = "Whether to enable Multi-AZ for the database."
  type        = bool
}

variable "deletion_protection" {
  description = "Whether to protect the database from deletion."
  type        = bool
}

variable "subnet_ids" {
  description = "Private subnet IDs used by the DB subnet group."
  type        = list(string)
}

variable "security_group_ids" {
  description = "Security groups attached to the database."
  type        = list(string)
}
