variable "project_name" {
  description = "Project identifier used in names."
  type        = string
}

variable "environment" {
  description = "Environment name used in names."
  type        = string
}

variable "subnet_id" {
  description = "Private subnet ID for the admin instance."
  type        = string
}

variable "security_group_id" {
  description = "Security group attached to the admin instance."
  type        = string
}

variable "instance_type" {
  description = "Admin EC2 instance type."
  type        = string
}
