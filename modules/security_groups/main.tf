locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "aws_security_group" "alb" {
  name        = "${local.name_prefix}-alb-sg"
  description = "Security group for the public application load balancer."
  vpc_id      = var.vpc_id

  ingress {
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTP from the internet."
    from_port   = 80
    protocol    = "tcp"
    to_port     = 80
  }

  ingress {
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow HTTPS from the internet."
    from_port   = 443
    protocol    = "tcp"
    to_port     = 443
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow outbound traffic."
    from_port   = 0
    protocol    = "-1"
    to_port     = 0
  }
}

resource "aws_security_group" "app" {
  name        = "${local.name_prefix}-app-sg"
  description = "Security group for Elastic Beanstalk application instances."
  vpc_id      = var.vpc_id

  ingress {
    cidr_blocks = [var.vpc_cidr]
    description = "Allow web traffic from within the VPC, including the load balancer."
    from_port   = var.app_port
    protocol    = "tcp"
    to_port     = var.app_port
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow outbound traffic for package downloads, logs, and AWS APIs."
    from_port   = 0
    protocol    = "-1"
    to_port     = 0
  }
}

resource "aws_security_group" "admin" {
  name        = "${local.name_prefix}-admin-sg"
  description = "Security group for the private admin EC2 instance accessed through Session Manager."
  vpc_id      = var.vpc_id

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow outbound access for Systems Manager and database administration."
    from_port   = 0
    protocol    = "-1"
    to_port     = 0
  }
}

resource "aws_security_group" "rds" {
  name        = "${local.name_prefix}-rds-sg"
  description = "Security group for the RDS database."
  vpc_id      = var.vpc_id

  ingress {
    description = "Allow database access from the Elastic Beanstalk application."
    from_port   = var.db_port
    protocol    = "tcp"
    to_port     = var.db_port
    security_groups = [
      aws_security_group.app.id,
    ]
  }

  ingress {
    description = "Allow database administration from the private admin EC2 instance."
    from_port   = var.db_port
    protocol    = "tcp"
    to_port     = var.db_port
    security_groups = [
      aws_security_group.admin.id,
    ]
  }

  egress {
    cidr_blocks = ["0.0.0.0/0"]
    description = "Allow outbound traffic."
    from_port   = 0
    protocol    = "-1"
    to_port     = 0
  }
}
