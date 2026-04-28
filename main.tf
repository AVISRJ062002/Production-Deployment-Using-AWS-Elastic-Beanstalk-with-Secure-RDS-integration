locals {
  database_port = coalesce(var.db_port, var.db_engine == "postgres" ? 5432 : 3306)

  common_tags = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = var.project_name
  }
}

data "archive_file" "app_bundle" {
  type        = "zip"
  source_dir  = "${path.module}/app"
  output_path = "${path.module}/sample-app.zip"
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

module "network" {
  source = "./modules/vpc"

  availability_zones   = var.availability_zones
  environment          = var.environment
  private_subnet_cidrs = var.private_subnet_cidrs
  project_name         = var.project_name
  public_subnet_cidrs  = var.public_subnet_cidrs
  vpc_cidr             = var.vpc_cidr
}

module "security" {
  source = "./modules/security_groups"

  app_port     = 80
  db_port      = local.database_port
  environment  = var.environment
  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
  vpc_id       = module.network.vpc_id
}

module "database" {
  source = "./modules/rds"

  allocated_storage       = var.db_allocated_storage
  backup_retention_period = var.db_backup_retention_period
  db_name                 = var.db_name
  db_username             = var.db_username
  deletion_protection     = var.db_deletion_protection
  engine                  = var.db_engine
  environment             = var.environment
  instance_class          = var.db_instance_class
  max_allocated_storage   = var.db_max_allocated_storage
  multi_az                = var.db_multi_az
  port                    = local.database_port
  project_name            = var.project_name
  security_group_ids      = [module.security.rds_sg_id]
  subnet_ids              = module.network.private_subnet_ids
}

module "admin" {
  source = "./modules/ec2"

  environment       = var.environment
  instance_type     = var.admin_instance_type
  project_name      = var.project_name
  security_group_id = module.security.admin_sg_id
  subnet_id         = module.network.private_subnet_ids[0]
}

resource "aws_s3_bucket" "app_artifacts" {
  bucket = "${var.project_name}-${var.environment}-eb-artifacts-${random_id.bucket_suffix.hex}"
}

resource "aws_s3_bucket_public_access_block" "app_artifacts" {
  bucket = aws_s3_bucket.app_artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "app_artifacts" {
  bucket = aws_s3_bucket.app_artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_versioning" "app_artifacts" {
  bucket = aws_s3_bucket.app_artifacts.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "app_artifacts" {
  bucket = aws_s3_bucket.app_artifacts.id

  rule {
    id     = "expire-old-app-bundles"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }
}

resource "aws_s3_object" "app_bundle" {
  bucket = aws_s3_bucket.app_artifacts.id
  key    = "app/${data.archive_file.app_bundle.output_md5}.zip"
  source = data.archive_file.app_bundle.output_path
  etag   = data.archive_file.app_bundle.output_md5
}

module "beanstalk" {
  source = "./modules/beanstalk"

  app_health_check_path = var.app_health_check_path
  app_name              = var.beanstalk_app_name
  app_sg_id             = module.security.app_sg_id
  app_subnet_ids        = module.network.private_subnet_ids
  app_version_label     = substr(data.archive_file.app_bundle.output_md5, 0, 12)
  db_engine             = var.db_engine
  db_host               = split(":", module.database.endpoint)[0]
  db_name               = module.database.db_name
  db_port               = local.database_port
  db_secret_arn         = module.database.master_user_secret_arn
  environment           = var.environment
  environment_name      = var.beanstalk_env_name
  instance_type         = var.app_instance_type
  lb_sg_id              = module.security.alb_sg_id
  lb_subnet_ids         = module.network.public_subnet_ids
  max_size              = var.app_max_size
  min_size              = var.app_min_size
  platform_arn          = var.beanstalk_platform_arn
  project_name          = var.project_name
  region                = var.region
  s3_bucket             = aws_s3_bucket.app_artifacts.id
  s3_key                = aws_s3_object.app_bundle.key
  vpc_id                = module.network.vpc_id

  depends_on = [aws_s3_object.app_bundle]
}
