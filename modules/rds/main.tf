locals {
  name_prefix = "${var.project_name}-${var.environment}"
}

resource "random_id" "final_snapshot" {
  byte_length = 4
}

resource "aws_db_subnet_group" "this" {
  name       = "${local.name_prefix}-db-subnets"
  subnet_ids = var.subnet_ids

  tags = {
    Name = "${local.name_prefix}-db-subnets"
  }
}

resource "aws_db_instance" "this" {
  allocated_storage           = var.allocated_storage
  auto_minor_version_upgrade  = true
  backup_retention_period     = var.backup_retention_period
  backup_window               = "03:00-04:00"
  copy_tags_to_snapshot       = true
  db_name                     = var.db_name
  db_subnet_group_name        = aws_db_subnet_group.this.name
  deletion_protection         = var.deletion_protection
  engine                      = var.engine
  final_snapshot_identifier   = "${local.name_prefix}-final-${random_id.final_snapshot.hex}"
  identifier                  = "${local.name_prefix}-db"
  instance_class              = var.instance_class
  maintenance_window          = "Sun:04:00-Sun:05:00"
  manage_master_user_password = true
  max_allocated_storage       = var.max_allocated_storage
  multi_az                    = var.multi_az
  port                        = var.port
  publicly_accessible         = false
  skip_final_snapshot         = false
  storage_encrypted           = true
  storage_type                = "gp3"
  username                    = var.db_username
  vpc_security_group_ids      = var.security_group_ids

  tags = {
    Name = "${local.name_prefix}-db"
  }
}
